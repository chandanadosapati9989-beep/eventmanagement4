import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'service_booking_pages.dart';

class SavedServicesPage extends StatefulWidget {
  const SavedServicesPage({super.key});

  @override
  State<SavedServicesPage> createState() => _SavedServicesPageState();
}

class _SavedServicesPageState extends State<SavedServicesPage> {
  List<String> _savedIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _savedIds = prefs.getStringList('saved_vendor_ids') ?? [];
      _isLoading = false;
    });
  }

  Future<void> _removeSaved(String vendorId) async {
    final prefs = await SharedPreferences.getInstance();
    _savedIds.remove(vendorId);
    await prefs.setStringList('saved_vendor_ids', _savedIds);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final savedVendors = ServiceCatalogData.allVendors
        .where((v) => _savedIds.contains(v.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Saved Services'),
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : savedVendors.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No saved venues or vendors yet',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap the heart icon on any service page to bookmark it.',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: savedVendors.length,
                  itemBuilder: (context, index) {
                    final vendor = savedVendors[index];
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: vendor.bannerColor,
                          child: Text(vendor.emoji, style: const TextStyle(fontSize: 26)),
                        ),
                        title: Text(
                          vendor.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${vendor.categoryTitle} • ${vendor.location}\nFrom ₹${vendor.startingPrice} ${vendor.priceUnit}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.red),
                          tooltip: 'Remove from Saved',
                          onPressed: () => _removeSaved(vendor.id),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ServiceDetailsPage(
                                vendor: vendor,
                                accentColor: const Color(0xFF6750E8),
                              ),
                            ),
                          ).then((_) => _loadSaved());
                        },
                      ),
                    );
                  },
                ),
    );
  }
}