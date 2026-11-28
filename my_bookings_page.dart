import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';     //This gives us access to the QrImageView
import 'guest_list_page.dart';
import 'receipt_pdf_helper.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<dynamic>> _serviceBookingsFuture;
  late Future<List<dynamic>> _eventBookingsFuture;
  void _showQrPassDialog({
  required String passCode,
  required String title,
  required String subtitle,
  required String holderName,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.qr_code_2, color: Color(0xFF6750E8)),
          SizedBox(width: 8),
          Text('Digital Entry Pass', style: TextStyle(fontSize: 18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF6750E8), width: 2),
              ),
              child: SizedBox(
                width: 180,
                height: 180,
                child: QrImageView(
                  data: passCode,
                  version: QrVersions.auto,
                  size: 180,
                ),
              ),
            ),
          const SizedBox(height: 12),
          SelectableText(
            passCode,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF6750E8),
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(
            '$holderName • $subtitle',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6750E8)),
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshAll();
  }

  void _refreshAll() {
    _serviceBookingsFuture = _fetchServiceBookings();
    _eventBookingsFuture = _fetchEventBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<List<dynamic>> _fetchServiceBookings() async {
    final token = await _getToken();
    if (token == null) throw Exception('Please log in to view bookings.');

    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/service-bookings/me'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['service_bookings'] as List<dynamic>;
    }
    throw Exception('Failed to load service bookings');
  }

  Future<List<dynamic>> _fetchEventBookings() async {
    final token = await _getToken();
    if (token == null) throw Exception('Please log in to view tickets.');

    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/bookings'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['bookings'] as List<dynamic>;
    }
    throw Exception('Failed to load event tickets');
  }

  Future<void> _cancelBooking({
    required String endpoint,
    required String title,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: Text('Are you sure you want to cancel "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final token = await _getToken();
    if (token == null || !mounted) return;

    final response = await http.patch(
      Uri.parse(endpoint),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully.')),
      );
      setState(() => _refreshAll());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not cancel booking.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.storefront), text: 'Event Services'),
            Tab(icon: Icon(Icons.confirmation_num), text: 'Event Tickets'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildServiceBookingsTab(),
          _buildEventTicketsTab(),
        ],
      ),
    );
  }

  Widget _buildServiceBookingsTab() {
    return FutureBuilder<List<dynamic>>(
      future: _serviceBookingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }

        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return const Center(
            child: Text(
              'No service bookings yet.\nBook a hall, catering, or decor from Home!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 15),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() => _refreshAll()),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final b = items[index] as Map<String, dynamic>;
              final isCancelled = b['status'] == 'Cancelled';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${b['booking_ref']} • ${b['category_title']}',
                            style: const TextStyle(
                              color: Color(0xFF6750E8),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Chip(
                            label: Text(
                              b['status'].toString(),
                              style: TextStyle(
                                color: isCancelled ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 11.5,
                              ),
                            ),
                            backgroundColor: isCancelled
                                ? Colors.red.withValues(alpha: 0.1)
                                : Colors.green.withValues(alpha: 0.1),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b['vendor_name'].toString(),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Package: ${b['package_name']}',
                        style: const TextStyle(color: Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '📅 ${b['event_date']}  •  ⏰ ${b['time_slot']}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '👥 ${b['guest_count']} Guests  •  📍 ${b['event_location']}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Payment Receipt Strip
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EEFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '💳 ${b['payment_status'] ?? 'Paid'}: ₹${b['amount_paid'] ?? b['total_amount']} (${b['payment_method'] ?? 'UPI'})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4A37B8),
                                ),
                              ),
                            ),
                            if ((b['transaction_ref'] ?? '').toString().isNotEmpty)
                              Text(
                                '${b['transaction_ref']}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Divider(height: 20),
                      if (!isCancelled)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF6750E8),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () => _showQrPassDialog(
                                passCode: 'PASS-${b['booking_ref']}',
                                title: b['vendor_name'].toString(),
                                subtitle: '${b['event_date']} • ${b['time_slot']}',
                                holderName: b['customer_name'].toString(),
                              ),
                              icon: const Icon(Icons.qr_code, size: 16),
                              label: const Text('QR Pass'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => GuestListPage(
                                      bookingRef: b['booking_ref']?.toString() ?? 'ES-SRV-${b['id']}',
                                      eventTitle: b['vendor_name']?.toString() ?? 'Event Booking',
                                      eventDate: b['event_date']?.toString() ?? '',
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.people_alt_outlined, size: 16),
                              label: const Text('Guests'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => ReceiptPdfHelper.generateAndPreviewServiceReceipt(b),
                              icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                              label: const Text('Receipt'),
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              onPressed: () => _cancelBooking(
                                endpoint:
                                    'http://127.0.0.1:8000/api/service-bookings/${b['id']}/cancel',
                                title: b['vendor_name'].toString(),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEventTicketsTab() {
    return FutureBuilder<List<dynamic>>(
      future: _eventBookingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }

        final tickets = snapshot.data ?? [];
        if (tickets.isEmpty) {
          return const Center(
            child: Text(
              'No event tickets booked yet.',
              style: TextStyle(color: Colors.black54, fontSize: 15),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() => _refreshAll()),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final t = tickets[index] as Map<String, dynamic>;
              final isCancelled = t['status'] == 'Cancelled';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ticket #${t['booking_id']}',
                            style: const TextStyle(
                              color: Color(0xFF6750E8),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Chip(
                            label: Text(
                              t['status'].toString(),
                              style: TextStyle(
                                color: isCancelled ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 11.5,
                              ),
                            ),
                            backgroundColor: isCancelled
                                ? Colors.red.withValues(alpha: 0.1)
                                : Colors.green.withValues(alpha: 0.1),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t['event_title'].toString(),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '📅 ${t['event_date']}  •  📍 ${t['event_location']}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Attendee: ${t['customer_name']} (${t['tickets']} ticket(s))',
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (!isCancelled) ...[
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF6750E8),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () => _showQrPassDialog(
                                passCode: 'PASS-TKT-${t['booking_id']}',
                                title: t['event_title'].toString(),
                                subtitle: '${t['event_date']} (${t['tickets']} ticket(s))',
                                holderName: t['customer_name'].toString(),
                              ),
                              icon: const Icon(Icons.qr_code, size: 16),
                              label: const Text('QR Ticket'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              onPressed: () => _cancelBooking(
                                endpoint:
                                    'http://127.0.0.1:8000/api/bookings/${t['booking_id']}/cancel',
                                title: t['event_title'].toString(),
                              ),
                              child: const Text('Cancel Ticket'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}