import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GuestListPage extends StatefulWidget {
  final String bookingRef;
  final String eventTitle;
  final String eventDate;

  const GuestListPage({
    super.key,
    required this.bookingRef,
    required this.eventTitle,
    required this.eventDate,
  });

  @override
  State<GuestListPage> createState() => _GuestListPageState();
}

class _GuestListPageState extends State<GuestListPage> {
  List<dynamic> _guests = [];
  Map<String, dynamic> _summary = {
    'total_invited_groups': 0,
    'attending_headcount': 0,
    'pending': 0,
    'declined': 0,
  };
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGuests();
  }

  Future<void> _fetchGuests() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/guests/${widget.bookingRef}'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _summary = data['summary'] ?? _summary;
          _guests = data['guests'] ?? [];
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showAddGuestDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    int plusOnes = 1;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Guest / Family'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Guest / Family Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Seats / Headcount:'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: plusOnes > 1
                            ? () => setDialogState(() => plusOnes--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$plusOnes',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      IconButton(
                        onPressed: () => setDialogState(() => plusOnes++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6750E8)),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Add Guest'),
            ),
          ],
        ),
      ),
    );

    if (added == true) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token != null) {
        await http.post(
          Uri.parse('http://127.0.0.1:8000/api/guests'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'booking_ref': widget.bookingRef,
            'guest_name': nameCtrl.text.trim(),
            'guest_phone': phoneCtrl.text.trim(),
            'plus_ones': plusOnes,
          }),
        );
        _fetchGuests();
      }
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _updateRsvp(int guestId, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) return;

    await http.patch(
      Uri.parse('http://127.0.0.1:8000/api/guests/$guestId/rsvp'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'rsvp_status': status}),
    );
    _fetchGuests();
  }

  Future<void> _deleteGuest(int guestId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) return;

    await http.delete(
      Uri.parse('http://127.0.0.1:8000/api/guests/$guestId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    _fetchGuests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Guest List & RSVP'),
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
        onPressed: _showAddGuestDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Guest'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchGuests,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.eventTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ref: ${widget.bookingRef} • Date: ${widget.eventDate}',
                          style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statBadge('Attending Seats', '${_summary['attending_headcount']}', Colors.green),
                            _statBadge('Pending', '${_summary['pending']}', Colors.orange),
                            _statBadge('Declined', '${_summary['declined']}', Colors.red),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_guests.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No guests added yet. Tap "+ Add Guest" to build your RSVP list!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    )
                  else
                    ..._guests.map((g) {
                      final status = g['rsvp_status'] ?? 'Pending';
                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${g['guest_name']} (${g['plus_ones']} ${g['plus_ones'] == 1 ? 'seat' : 'seats'})',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18, color: Color(0xFF6750E8)),
                                    tooltip: 'Copy Invite Code',
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(
                                          text:
                                              'You are invited to ${widget.eventTitle} on ${widget.eventDate}! Invite Code: ${g['invite_code']}',
                                        ),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Copied invite (${g['invite_code']})!')),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                    onPressed: () => _deleteGuest(g['id']),
                                  ),
                                ],
                              ),
                              Text(
                                'Code: ${g['invite_code']}${(g['guest_phone'] ?? '').toString().isNotEmpty ? ' • ${g['guest_phone']}' : ''}',
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: ['Attending', 'Pending', 'Declined'].map((opt) {
                                  final selected = status == opt;
                                  return ChoiceChip(
                                    label: Text(opt, style: const TextStyle(fontSize: 12)),
                                    selected: selected,
                                    selectedColor: opt == 'Attending'
                                        ? Colors.green.shade200
                                        : (opt == 'Declined'
                                            ? Colors.red.shade200
                                            : Colors.amber.shade200),
                                    onSelected: (_) => _updateRsvp(g['id'], opt),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _statBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}