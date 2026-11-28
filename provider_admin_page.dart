import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ProviderAdminPage extends StatefulWidget {
  final String userRole;

  const ProviderAdminPage({
    super.key,
    this.userRole = 'admin',
  });

  @override
  State<ProviderAdminPage> createState() => _ProviderAdminPageState();
}

class _ProviderAdminPageState extends State<ProviderAdminPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _capacityController = TextEditingController();
  final _packageNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _passCodeController = TextEditingController();

  String _selectedCategory = 'Function Halls';
  String _selectedSubCategory = 'Marriage Halls';
  String _selectedUnit = 'per day';
  bool _isPublishing = false;

  late Future<dynamic> _adminOverviewFuture;
  List<dynamic> _providerBookings = [];
  bool _loadingProviderBookings = true;

  Future<void> _fetchProviderBookings() async {
    setState(() => _loadingProviderBookings = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/provider/bookings'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _providerBookings = data['bookings'] ?? [];
          _loadingProviderBookings = false;
        });
      } else if (mounted) {
        setState(() => _loadingProviderBookings = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProviderBookings = false);
    }
  }

  Future<void> _updateBookingStatus(int bookingId, String newStatus) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) return;

      final response = await http.patch(
        Uri.parse('http://127.0.0.1:8000/api/provider/bookings/$bookingId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': newStatus}),
      );

      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking marked as $newStatus!')),
        );
        _fetchProviderBookings();
      }
    } catch (_) {}
  }

  static const Map<String, List<String>> _categoryMap = {
    'Function Halls': [
      'Marriage Halls',
      'Birthday Halls',
      'Engagement Venues',
      'Conference Halls',
    ],
    'Food & Catering': [
      'Wedding Catering',
      'Birthday Packages',
      'Pure Veg Menus',
      'Non-Veg Feasts',
    ],
    'Decoration': [
      'Wedding Stage',
      'Birthday Themes',
      'Floral & Mandap',
      'Lighting & Entry',
    ],
    'Photography': [
      'Wedding Photo & Video',
      'Pre-Wedding Shoots',
      'Birthday Candid',
      'Cinematic Reels',
    ],
    'Entertainment': [
      'DJs & Sound',
      'Live Music Bands',
      'Event Anchors',
      'Dance Performers',
    ],
    'More Services': [
      'Guest Hotels',
      'Wedding Cars & Buses',
      'Bridal Makeup & Mehendi',
      'Full Event Planners',
    ],
  };

  static const List<String> _priceUnits = [
    'per day',
    'per slot',
    'per plate',
    'per setup',
    'per event',
    'per vehicle',
    'complete package',
  ];

  @override
  void initState() {
    super.initState();
    _fetchProviderBookings();
    if (widget.userRole == 'admin') {
      _adminOverviewFuture = _fetchAdminOverview();
    }
  }
  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _packageNameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _passCodeController.dispose();
    super.dispose();
  }

  Future<dynamic> _fetchAdminOverview() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      throw Exception('Please login to view admin overview.');
    }

    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/admin/overview'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load admin overview.');
    }
  }

  Future<void> _publishService() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPublishing = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login before publishing a service.')),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/provider/services'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'category_title': _selectedCategory,
          'sub_category': _selectedSubCategory,
          'name': _nameController.text.trim(),
          'location': _locationController.text.trim(),
          'capacity_or_spec': _capacityController.text.trim(),
          'package_name': _packageNameController.text.trim(),
          'price': int.tryParse(_priceController.text.trim()) ?? 0,
          'price_unit': _selectedUnit,
          'description': _descriptionController.text.trim(),
        }),
      );

      final result = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200) {
        _formKey.currentState!.reset();
        _nameController.clear();
        _locationController.clear();
        _capacityController.clear();
        _packageNameController.clear();
        _priceController.clear();
        _descriptionController.clear();

        setState(() {
          _adminOverviewFuture = _fetchAdminOverview();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Service published successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['detail']?.toString() ?? 'Could not publish service.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not connect to EventSphere server.')),
      );
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }
Future<void> _verifyPassCode(String code) async {
    if (code.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) return;

      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/verify-pass'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'pass_code': code.trim()}),
      );

      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200) {
        _passCodeController.clear();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('✅ Entry Approved'),
            content: Text(
              'Pass: ${data['pass_code']}\n'
              'Guest: ${data['holder_name']}\n'
              'Booking: ${data['title']}',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['detail']?.toString() ?? 'Invalid pass'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not connect to verification server.')),
      );
    }
  }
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
              child: QrImageView(
                data: passCode,
                version: QrVersions.auto,
                size: 180,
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
  Widget build(BuildContext context) {
    if (widget.userRole != 'admin') {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F6FC),
        appBar: AppBar(
          title: const Text('Provider Studio'),
          backgroundColor: const Color(0xFF6750E8),
          foregroundColor: Colors.white,
        ),
        body: _buildProviderTab(),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F6FC),
        appBar: AppBar(
          title: const Text('Provider & Admin Hub'),
          backgroundColor: const Color(0xFF6750E8),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.add_business_rounded), text: 'Provider Studio'),
              Tab(icon: Icon(Icons.admin_panel_settings_rounded), text: 'Admin Overview'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildProviderTab(),
            _buildAdminTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderTab() {
    final subCategories = _categoryMap[_selectedCategory] ?? ['General'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6750E8), Color(0xFF8B74F9)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'List Your Event Service',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Publish halls, catering, decor, or photography packages to EventSphere.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Service Category',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              items: _categoryMap.keys
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
                    _selectedSubCategory = _categoryMap[val]!.first;
                  });
                }
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: subCategories.contains(_selectedSubCategory)
                  ? _selectedSubCategory
                  : subCategories.first,
              decoration: InputDecoration(
                labelText: 'Sub-Category',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              items: subCategories
                  .map((sub) => DropdownMenuItem(value: sub, child: Text(sub)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedSubCategory = val);
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Business / Venue Name',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter business name' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Location / Area',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter location' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _capacityController,
              decoration: InputDecoration(
                labelText: 'Capacity or Key Spec (e.g. 500 Guests • AC Indoor)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter capacity or spec' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _packageNameController,
              decoration: InputDecoration(
                labelText: 'Package Title (e.g. Grand Wedding Full-Day)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter package title' : null,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price (₹)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    validator: (v) {
                      final parsed = int.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter valid price';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    items: _priceUnits
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Service Description & Inclusions',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter description' : null,
            ),
            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6750E8),
                ),
                onPressed: _isPublishing ? null : _publishService,
                icon: const Icon(Icons.publish_rounded),
                label: _isPublishing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Publish Service Listing',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Incoming Customer Bookings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Bookings',
              onPressed: _fetchProviderBookings,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loadingProviderBookings)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (_providerBookings.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No incoming bookings for your services yet.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          )
        else
          ..._providerBookings.map((b) {
            final status = b['status']?.toString() ?? 'Confirmed';
            final isConfirmed = status == 'Confirmed';
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          b['booking_ref'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6750E8),
                          ),
                        ),
                        Chip(
                          label: Text(
                            status,
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: status == 'Completed'
                              ? Colors.green.shade100
                              : (status == 'Declined'
                                  ? Colors.red.shade100
                                  : Colors.amber.shade100),
                        ),
                      ],
                    ),
                    Text(
                      '${b['vendor_name']} • ${b['package_name']}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text('Customer: ${b['customer_name']} (${b['customer_phone']})'),
                    Text('Date: ${b['event_date']} • ${b['time_slot']} • ${b['guest_count']} Guests'),
                    Text('Amount: ₹${b['total_amount']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (isConfirmed) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _updateBookingStatus(b['id'], 'Declined'),
                              icon: const Icon(Icons.close, color: Colors.red, size: 18),
                              label: const Text('Decline', style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: Colors.green),
                              onPressed: () => _updateBookingStatus(b['id'], 'Completed'),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Mark Completed'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminTab() {
    return FutureBuilder<dynamic>(
      future: _adminOverviewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${snapshot.error}'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _adminOverviewFuture = _fetchAdminOverview();
                    });
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data ?? {};
        final stats = (data['stats'] as Map<String, dynamic>?) ?? {};
        final recentBookings = (data['recent_bookings'] as List<dynamic>?) ?? [];

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {
              _adminOverviewFuture = _fetchAdminOverview();
            });
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF6750E8).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.qr_code_scanner, color: Color(0xFF6750E8)),
                          SizedBox(width: 8),
                          Text(
                            'QR / Gate Entry Verification',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _passCodeController,
                              decoration: InputDecoration(
                                hintText: 'Paste Pass (e.g. PASS-ES-SRV-1)',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF6750E8),
                            ),
                            onPressed: () => _verifyPassCode(_passCodeController.text),
                            child: const Text('Verify'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Platform Metrics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    _buildStatCard(
                      'Active Revenue',
                      '₹${stats['active_revenue'] ?? 0}',
                      Icons.currency_rupee,
                      Colors.green,
                    ),
                    _buildStatCard(
                      'Service Bookings',
                      '${stats['total_service_bookings'] ?? 0}',
                      Icons.event_available,
                      const Color(0xFF6750E8),
                    ),
                    _buildStatCard(
                      'Registered Users',
                      '${stats['total_users'] ?? 0}',
                      Icons.people_alt_rounded,
                      Colors.blue,
                    ),
                    _buildStatCard(
                      'Provider Listings',
                      '${stats['custom_services'] ?? 0}',
                      Icons.storefront_rounded,
                      Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 22),
                const Text(
                  'Recent Service Bookings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                if (recentBookings.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No service bookings recorded yet.'),
                  )
                else
                  ...recentBookings.map((b) {
                    final isCancelled = b['status'] == 'Cancelled';
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        title: Text(
                          '${b['vendor_name']} (${b['booking_ref']})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        subtitle: Text(
                          'Customer: ${b['customer_name']} • ${b['event_date']}\nCategory: ${b['category_title']}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${b['total_amount']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isCancelled
                                    ? Colors.red.shade50
                                    : Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${b['status']}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isCancelled ? Colors.red : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}