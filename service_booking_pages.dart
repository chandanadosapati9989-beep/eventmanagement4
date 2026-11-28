import 'package:flutter/material.dart';
import 'main.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ServicePackageOption {
  final String name;
  final int price;
  final String unit;
  final List<String> features;

  const ServicePackageOption({
    required this.name,
    required this.price,
    required this.unit,
    required this.features,
  });
}

class ServiceVendor {
  final String id;
  final String categoryTitle;
  final String subCategory;
  final String name;
  final String location;
  final double rating;
  final int reviewCount;
  final String emoji;
  final Color bannerColor;
  final String capacityOrSpec;
  final int startingPrice;
  final String priceUnit;
  final bool isVerified;
  final String description;
  final List<String> highlights;
  final List<ServicePackageOption> packages;

  const ServiceVendor({
    required this.id,
    required this.categoryTitle,
    required this.subCategory,
    required this.name,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.emoji,
    required this.bannerColor,
    required this.capacityOrSpec,
    required this.startingPrice,
    required this.priceUnit,
    this.isVerified = true,
    required this.description,
    required this.highlights,
    required this.packages,
  });
}

class ServiceCatalogData {
  static const List<ServiceVendor> allVendors = [
    // 1. FUNCTION HALLS
    ServiceVendor(
      id: 'hall_1',
      categoryTitle: 'Function Halls',
      subCategory: 'Marriage Halls',
      name: 'Royal Grandeur Convention Hall',
      location: 'Gachibowli, Hyderabad',
      rating: 4.9,
      reviewCount: 214,
      emoji: '🏛️',
      bannerColor: Color(0xFFEDE7F6),
      capacityOrSpec: '500 - 1,200 Guests • AC Indoor',
      startingPrice: 85000,
      priceUnit: 'per day',
      description:
          'Pillarless luxury convention hall with grand chandeliers, bridal green rooms, valet parking for 200 cars, and dedicated dining floor.',
      highlights: [
        'Centralized Air Conditioning',
        '200+ Valet Parking',
        '4 Bridal & VIP Suites',
        '100% Power Backup',
      ],
      packages: [
        ServicePackageOption(
          name: 'Classic Hall Rental',
          price: 85000,
          unit: 'per day',
          features: ['Main Hall + Dining Area', 'Basic Lighting & Chairs', 'Valet Parking'],
        ),
        ServicePackageOption(
          name: 'Grand Wedding Full-Day',
          price: 135000,
          unit: 'per day',
          features: ['24-Hour Access', '4 AC Guest Suites', 'Stage Truss & Sound Setup'],
        ),
      ],
    ),
    ServiceVendor(
      id: 'hall_2',
      categoryTitle: 'Function Halls',
      subCategory: 'Birthday Halls',
      name: 'Sparkle & Joy Boutique Banquet',
      location: 'Jubilee Hills, Hyderabad',
      rating: 4.7,
      reviewCount: 98,
      emoji: '🎈',
      bannerColor: Color(0xFFFFF3E0),
      capacityOrSpec: '80 - 250 Guests • Banquet',
      startingPrice: 25000,
      priceUnit: 'per slot',
      description:
          'Cozy, vibrant indoor banquet tailored for milestone birthdays, baby showers, and intimate family celebrations.',
      highlights: [
        'Built-in LED Backdrop',
        'Kids Play Corner',
        'Custom Music System',
        'Flexible 5-Hour Slots',
      ],
      packages: [
        ServicePackageOption(
          name: 'Half-Day Celebration Slot',
          price: 25000,
          unit: '5 hours',
          features: ['AC Banquet Hall', 'Basic Balloon Arch', 'Sound System'],
        ),
        ServicePackageOption(
          name: 'Full-Day Party Hall',
          price: 42000,
          unit: '10 hours',
          features: ['Full Day Access', 'LED Wall + Projector', '2 Changing Rooms'],
        ),
      ],
    ),
    ServiceVendor(
      id: 'hall_3',
      categoryTitle: 'Function Halls',
      subCategory: 'Conference Halls',
      name: 'Apex Corporate Summit Center',
      location: 'HITEC City, Hyderabad',
      rating: 4.8,
      reviewCount: 76,
      emoji: '🏢',
      bannerColor: Color(0xFFE3F2FD),
      capacityOrSpec: '100 - 400 Guests • Auditorium',
      startingPrice: 40000,
      priceUnit: 'per day',
      description:
          'Modern corporate auditorium with 4K dual projection screens, high-speed Wi-Fi, podium mics, and executive breakout lounges.',
      highlights: [
        '4K Dual Projectors',
        '1 Gbps Dedicated Wi-Fi',
        'Lapel & Podium Mics',
        'Executive Networking Lounge',
      ],
      packages: [
        ServicePackageOption(
          name: 'Business Seminar Pack',
          price: 40000,
          unit: 'per day',
          features: ['Auditorium Seating', 'AV & Mic Setup', 'High-Speed Wi-Fi'],
        ),
      ],
    ),

    // 2. FOOD & CATERING
    ServiceVendor(
      id: 'food_1',
      categoryTitle: 'Food & Catering',
      subCategory: 'Wedding Catering',
      name: 'Nizam’s Royal Feast Caterers',
      location: 'Banjara Hills, Hyderabad',
      rating: 4.9,
      reviewCount: 310,
      emoji: '🍛',
      bannerColor: Color(0xFFFBE9E7),
      capacityOrSpec: 'Veg & Non-Veg • Live Counters',
      startingPrice: 650,
      priceUnit: 'per plate',
      description:
          'Authentic Hyderabadi & multi-cuisine wedding catering with live chaat, tandoor, biryani handis, and uniformed buffet stewards.',
      highlights: [
        'Live Chaat & Dosa Counters',
        'Authentic Dum Biryani',
        'Uniformed Serving Staff',
        'Complimentary Tasting Session',
      ],
      packages: [
        ServicePackageOption(
          name: 'Silver Veg & Non-Veg Menu',
          price: 650,
          unit: 'per plate',
          features: ['3 Starters', '2 Main Courses + Biryani', '2 Desserts + Welcome Drink'],
        ),
        ServicePackageOption(
          name: 'Royal Maharaja Banquet',
          price: 950,
          unit: 'per plate',
          features: ['6 Live Counters', '5 Main Courses', '4 Exotic Desserts + Paan Counter'],
        ),
      ],
    ),
    ServiceVendor(
      id: 'food_2',
      categoryTitle: 'Food & Catering',
      subCategory: 'Pure Veg Menus',
      name: 'Sattvik Pure Veg Caterers',
      location: 'Secunderabad, Hyderabad',
      rating: 4.8,
      reviewCount: 165,
      emoji: '🥗',
      bannerColor: Color(0xFFE8F5E9),
      capacityOrSpec: '100% Pure Veg • Jain Options',
      startingPrice: 450,
      priceUnit: 'per plate',
      description:
          'Dedicated pure-vegetarian kitchen offering traditional South Indian banana-leaf feasts and North Indian festive spreads.',
      highlights: [
        '100% Pure Veg Kitchen',
        'Jain & No-Onion-Garlic Menus',
        'Traditional Banana Leaf Service',
        'Hygienic Live Jalebi Counter',
      ],
      packages: [
        ServicePackageOption(
          name: 'Traditional Festive Thali',
          price: 450,
          unit: 'per plate',
          features: ['2 Welcome Drinks', '12 Traditional Items', '2 Sweets'],
        ),
      ],
    ),

    // 3. DECORATION
    ServiceVendor(
      id: 'decor_1',
      categoryTitle: 'Decoration',
      subCategory: 'Wedding Stage',
      name: 'Aura Floral & Mandap Designs',
      location: 'Madhapur, Hyderabad',
      rating: 4.9,
      reviewCount: 142,
      emoji: '💐',
      bannerColor: Color(0xFFFCE4EC),
      capacityOrSpec: 'Fresh Flowers • Custom Mandaps',
      startingPrice: 35000,
      priceUnit: 'per setup',
      description:
          'Bespoke floral stages, pastel drape mandaps, warm fairy-light walkways, and grand varmala entry setups.',
      highlights: [
        'Fresh Orchids & Marigold',
        'Custom Name Monograms',
        'Walkway & Entrance Arch',
        'Warm Ambient Uplighting',
      ],
      packages: [
        ServicePackageOption(
          name: 'Pastel Floral Stage',
          price: 35000,
          unit: 'per setup',
          features: ['24ft Floral Backdrop', 'Couple Sofa', 'Entrance Arch'],
        ),
        ServicePackageOption(
          name: 'Grand Palace Mandap & Entry',
          price: 75000,
          unit: 'per setup',
          features: ['Full Mandap + Stage', '60ft Floral Walkway', 'Cold Pyro Entry Setup'],
        ),
      ],
    ),
    ServiceVendor(
      id: 'decor_2',
      categoryTitle: 'Decoration',
      subCategory: 'Birthday Themes',
      name: 'Wonderland Party Stylists',
      location: 'Kondapur, Hyderabad',
      rating: 4.7,
      reviewCount: 89,
      emoji: '🎪',
      bannerColor: Color(0xFFF3E5F5),
      capacityOrSpec: '3D Themes • Balloon Art',
      startingPrice: 12000,
      priceUnit: 'per setup',
      description:
          'Custom 3D birthday backdrops, organic balloon garlands, neon LED signs, and themed cake pedestals.',
      highlights: [
        '50+ Kids & Adult Themes',
        'Custom Neon Name Sign',
        'Cake Pedestal Trio',
        'Photo Booth Props',
      ],
      packages: [
        ServicePackageOption(
          name: 'Chic Balloon & Neon Setup',
          price: 12000,
          unit: 'per setup',
          features: ['12ft Backdrop Ring', '200 Chrome Balloons', 'LED Happy Birthday Sign'],
        ),
      ],
    ),

    // 4. PHOTOGRAPHY
    ServiceVendor(
      id: 'photo_1',
      categoryTitle: 'Photography',
      subCategory: 'Wedding Photo & Video',
      name: 'LensCraft Cinematic Studios',
      location: 'Film Nagar, Hyderabad',
      rating: 4.9,
      reviewCount: 187,
      emoji: '📸',
      bannerColor: Color(0xFFE0F2F1),
      capacityOrSpec: '4K Drone • Candid + Traditional',
      startingPrice: 45000,
      priceUnit: 'per day',
      description:
          'Award-winning wedding storytellers delivering candid photography, 4K drone aerials, same-day reels, and luxury photo albums.',
      highlights: [
        'Candid + Traditional Crew',
        '4K DJI Drone Coverage',
        'Same-Day Instagram Reel',
        '40-Page Italian Leather Album',
      ],
      packages: [
        ServicePackageOption(
          name: 'Essential Event Crew',
          price: 45000,
          unit: 'per day',
          features: ['1 Candid + 1 Traditional Photographer', '1 Videographer', 'All Edited Photos'],
        ),
        ServicePackageOption(
          name: 'Cinema Royal Package',
          price: 90000,
          unit: 'per day',
          features: ['5-Member Crew + Drone', 'Cinematic Highlight Film', '2 Luxury Albums'],
        ),
      ],
    ),

    // 5. ENTERTAINMENT
    ServiceVendor(
      id: 'ent_1',
      categoryTitle: 'Entertainment',
      subCategory: 'DJs & Sound',
      name: 'PulseBeat Pro DJ & Concert Sound',
      location: 'Kukatpally, Hyderabad',
      rating: 4.8,
      reviewCount: 129,
      emoji: '🎧',
      bannerColor: Color(0xFFE8EAF6),
      capacityOrSpec: 'JBL Line Array • LED Dance Floor',
      startingPrice: 18000,
      priceUnit: 'per event',
      description:
          'High-energy Bollywood, Tollywood, and EDM DJ sets paired with concert-grade JBL line arrays, CO2 jets, and intelligent beam lights.',
      highlights: [
        'JBL Concert Sound System',
        'DMX Moving Head Lights',
        'Custom Playlist Curation',
        'Smoke & Sparkular Effects',
      ],
      packages: [
        ServicePackageOption(
          name: 'Party DJ + Sound Rig',
          price: 18000,
          unit: '4 hours',
          features: ['Pro DJ + Console', '4 Top + 2 Bass Speakers', 'Party Lighting'],
        ),
        ServicePackageOption(
          name: 'Sangeet & Fest Mega Rig',
          price: 45000,
          unit: '6 hours',
          features: ['Line Array Sound', 'LED Dance Floor', 'CO2 Jets + Emcee'],
        ),
      ],
    ),

    // 6. MORE SERVICES
    ServiceVendor(
      id: 'more_1',
      categoryTitle: 'More Services',
      subCategory: 'Full Event Planners',
      name: 'EventSphere Signature Wedding & Party Combo',
      location: 'All Hyderabad Zones',
      rating: 4.9,
      reviewCount: 256,
      emoji: '👑',
      bannerColor: Color(0xFFF3E5F5),
      capacityOrSpec: 'Hall + Food + Decor + Photo',
      startingPrice: 149000,
      priceUnit: 'complete bundle',
      description:
          'End-to-end event bundle combining a premium AC hall, 200-guest catering, designer stage decor, and candid photography at 20% off.',
      highlights: [
        'Dedicated Event Manager',
        'Hall + Catering + Decor Included',
        'Candid Photography Included',
        '20% Combo Savings',
      ],
      packages: [
        ServicePackageOption(
          name: 'All-in-One Celebration Bundle (200 Guests)',
          price: 149000,
          unit: 'complete package',
          features: ['AC Banquet Hall', '200-Plate Buffet', 'Stage & Entrance Decor', 'Photo + Video'],
        ),
      ],
    ),
    ServiceVendor(
      id: 'more_2',
      categoryTitle: 'More Services',
      subCategory: 'Wedding Cars & Buses',
      name: 'Royal Wheels Luxury Fleet & Guest Coaches',
      location: 'Begumpet, Hyderabad',
      rating: 4.8,
      reviewCount: 94,
      emoji: '🚘',
      bannerColor: Color(0xFFE1F5FE),
      capacityOrSpec: 'Luxury Sedans • 45-Seater AC Buses',
      startingPrice: 8500,
      priceUnit: 'per vehicle',
      description:
          'Chauffeur-driven decorated luxury cars for the couple and AC Volvo coaches for outstation wedding guest transfers.',
      highlights: [
        'Fresh Floral Car Decoration',
        'Uniformed Chauffeurs',
        '45-Seater AC Guest Buses',
        'Airport & Station Pickups',
      ],
      packages: [
        ServicePackageOption(
          name: 'Decorated Luxury Sedan (8 Hrs)',
          price: 8500,
          unit: 'per day',
          features: ['Chauffeur + Fuel (80 km)', 'Floral Bonnet Decor'],
        ),
      ],
    ),
  ];

  static List<ServiceVendor> getByCategory(
    String categoryTitle,
    String subCategory,
    String query,
  ) {
    return allVendors.where((v) {
      final matchesCategory = v.categoryTitle == categoryTitle;
      final matchesSub =
          subCategory.startsWith('All ') || v.subCategory == subCategory;
      final q = query.toLowerCase().trim();
      final matchesQuery = q.isEmpty ||
          v.name.toLowerCase().contains(q) ||
          v.location.toLowerCase().contains(q) ||
          v.subCategory.toLowerCase().contains(q);
      return matchesCategory && matchesSub && matchesQuery;
    }).toList();
  }
}

/// Phase 2: Service Listings Page
class ServiceCategoryPage extends StatefulWidget {
  final BookingServiceItem service;
  final String? initialSubCategory;

  const ServiceCategoryPage({
    super.key,
    required this.service,
    this.initialSubCategory,
  });

  @override
  State<ServiceCategoryPage> createState() => _ServiceCategoryPageState();
}

class _ServiceCategoryPageState extends State<ServiceCategoryPage> {
  late String selectedSubCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<ServiceVendor> _dynamicVendors = [];

  @override
  void initState() {
    super.initState();
    selectedSubCategory =
        widget.initialSubCategory ?? widget.service.subCategories.first;
    _fetchProviderServices();
  }

  Future<void> _fetchProviderServices() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/services'),
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['services'] ?? [];
        setState(() {
          _dynamicVendors = items.map((s) {
            return ServiceVendor(
              id: s['id'].toString(),
              categoryTitle: s['category_title'] ?? '',
              subCategory: s['sub_category'] ?? '',
              name: s['name'] ?? '',
              location: s['location'] ?? '',
              rating: 4.8,
              reviewCount: 1,
              emoji: '✨',
              bannerColor: const Color(0xFFEDE7F6),
              capacityOrSpec: s['capacity_or_spec'] ?? '',
              startingPrice: int.tryParse(s['price'].toString()) ?? 0,
              priceUnit: s['price_unit'] ?? 'per day',
              description: s['description'] ?? '',
              highlights: const [
                'Verified EventSphere Partner',
                'Instant Online Booking',
                'Flexible Advance Payment',
              ],
              packages: [
                ServicePackageOption(
                  name: s['package_name'] ?? 'Standard Package',
                  price: int.tryParse(s['price'].toString()) ?? 0,
                  unit: s['price_unit'] ?? 'per day',
                  features: [
                    s['capacity_or_spec'] ?? 'Full Event Support',
                    'Confirmed Booking & Receipt',
                  ],
                ),
              ],
            );
          }).toList();
        });
      }
    } catch (_) {}
  }


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final staticVendors = ServiceCatalogData.getByCategory(
      widget.service.title,
      selectedSubCategory,
      _searchQuery,
    );

    final matchingDynamic = _dynamicVendors.where((v) {
      final matchesCategory = v.categoryTitle == widget.service.title;
      final matchesSub =
          selectedSubCategory.startsWith('All ') || v.subCategory == selectedSubCategory;
      final q = _searchQuery.toLowerCase().trim();
      final matchesQuery = q.isEmpty ||
          v.name.toLowerCase().contains(q) ||
          v.location.toLowerCase().contains(q) ||
          v.subCategory.toLowerCase().contains(q);
      return matchesCategory && matchesSub && matchesQuery;
    }).toList();

    final vendors = [...matchingDynamic, ...staticVendors];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: Text(widget.service.title),
        backgroundColor: widget.service.accentColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search + Subcategory Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search ${widget.service.title.toLowerCase()} by name or area...',
                    prefixIcon: Icon(Icons.search, color: widget.service.accentColor),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF7F6FC),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: widget.service.subCategories.map((sub) {
                      final isSelected = selectedSubCategory == sub;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(sub),
                          selected: isSelected,
                          selectedColor: widget.service.accentColor,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) {
                            setState(() => selectedSubCategory = sub);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Vendor List
          Expanded(
            child: vendors.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.service.icon,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No listings in "$selectedSubCategory" yet',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                selectedSubCategory =
                                    widget.service.subCategories.first;
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                            child: const Text('Show All in Category'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: vendors.length,
                    itemBuilder: (context, index) {
                      final vendor = vendors[index];
                      return _buildVendorCard(context, vendor);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorCard(BuildContext context, ServiceVendor vendor) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ServiceDetailsPage(
                vendor: vendor,
                accentColor: widget.service.accentColor,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visual Header
            Container(
              height: 130,
              width: double.infinity,
              color: vendor.bannerColor,
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      vendor.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                  if (vendor.isVerified)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified,
                              size: 14,
                              color: widget.service.accentColor,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${vendor.rating} (${vendor.reviewCount})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Details Body
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.subCategory.toUpperCase(),
                    style: TextStyle(
                      color: widget.service.accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vendor.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          vendor.location,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vendor.capacityOrSpec,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Starting from',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            '₹${vendor.startingPrice} ${vendor.priceUnit}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.service.accentColor,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ServiceDetailsPage(
                                vendor: vendor,
                                accentColor: widget.service.accentColor,
                              ),
                            ),
                          );
                        },
                        child: const Text('View Packages'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Phase 2: Vendor Details & Package Selector Screen
class ServiceDetailsPage extends StatefulWidget {
  final ServiceVendor vendor;
  final Color accentColor;

  const ServiceDetailsPage({
    super.key,
    required this.vendor,
    required this.accentColor,
  });

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  int _selectedPackageIndex = 0;
  bool _isSaved = false;
  List<dynamic> _reviews = [];
  bool _loadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarkState();
    _fetchReviews();
  }

  Future<void> _loadBookmarkState() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('saved_vendor_ids') ?? [];
    if (mounted) {
      setState(() => _isSaved = saved.contains(widget.vendor.id));
    }
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('saved_vendor_ids') ?? [];
    if (saved.contains(widget.vendor.id)) {
      saved.remove(widget.vendor.id);
    } else {
      saved.add(widget.vendor.id);
    }
    await prefs.setStringList('saved_vendor_ids', saved);
    if (!mounted) return;
    setState(() => _isSaved = !_isSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isSaved ? 'Saved to your wishlist ❤️' : 'Removed from saved'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _fetchReviews() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/reviews/${widget.vendor.id}'),
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _reviews = data['reviews'] ?? [];
          _loadingReviews = false;
        });
      } else if (mounted) {
        setState(() => _loadingReviews = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  Future<void> _openWriteReviewDialog() async {
    int selectedRating = 5;
    final commentCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Write a Review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    icon: Icon(
                      star <= selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 30,
                    ),
                    onPressed: () => setDialogState(() => selectedRating = star),
                  );
                }),
              ),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Share your experience with this service...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: widget.accentColor),
              onPressed: () {
                if (commentCtrl.text.trim().length < 2) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Post Review'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token != null) {
        await http.post(
          Uri.parse('http://127.0.0.1:8000/api/reviews'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'vendor_id': widget.vendor.id,
            'rating': selectedRating,
            'comment': commentCtrl.text.trim(),
          }),
        );
        _fetchReviews();
      }
    }
    commentCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedPkg = widget.vendor.packages[_selectedPackageIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        actions: [
  IconButton(
    icon: Icon(_isSaved ? Icons.favorite : Icons.favorite_border),
    tooltip: _isSaved ? 'Saved' : 'Save Service',
    onPressed: _toggleBookmark,
  ),
],
        title: Text(widget.vendor.categoryTitle),
        backgroundColor: widget.accentColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner
            Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.vendor.bannerColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  widget.vendor.emoji,
                  style: const TextStyle(fontSize: 84),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Title & Rating
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.vendor.name,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.vendor.rating}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 17, color: widget.accentColor),
                const SizedBox(width: 4),
                Text(
                  widget.vendor.location,
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              widget.vendor.description,
              style: const TextStyle(
                fontSize: 14.5,
                color: Colors.black87,
                height: 1.45,
              ),
            ),

            const SizedBox(height: 22),
            const Text(
              'Key Highlights',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.vendor.highlights.map((item) {
                return Chip(
                  avatar: Icon(
                    Icons.check_circle,
                    size: 16,
                    color: widget.accentColor,
                  ),
                  label: Text(item, style: const TextStyle(fontSize: 12.5)),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: Colors.grey.shade200),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            const Text(
              'Select a Package',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...List.generate(widget.vendor.packages.length, (index) {
              final pkg = widget.vendor.packages[index];
              final isSelected = _selectedPackageIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedPackageIndex = index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? widget.accentColor
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              pkg.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.5,
                              ),
                            ),
                          ),
                          Text(
                            '₹${pkg.price} / ${pkg.unit}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: widget.accentColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...pkg.features.map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.done,
                                size: 15,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                f,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text(
      'Customer Reviews (${_reviews.length})',
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    TextButton.icon(
      onPressed: _openWriteReviewDialog,
      icon: const Icon(Icons.rate_review_outlined, size: 18),
      label: const Text('Write Review'),
    ),
  ],
),
if (_loadingReviews)
  const Padding(
    padding: EdgeInsets.all(12),
    child: CircularProgressIndicator(),
  )
else if (_reviews.isEmpty)
  const Text(
    'No reviews yet. Be the first to share your feedback!',
    style: TextStyle(color: Colors.black54, fontSize: 13),
  )
else
  ..._reviews.map((r) => Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                r['user_name'] ?? 'Guest',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                '⭐ ${r['rating']}/5',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(r['comment'] ?? ''),
          ),
        ),
      )),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedPkg.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      '₹${selectedPkg.price} (${selectedPkg.unit})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ServiceBookingFormPage(
                        vendor: widget.vendor,
                        selectedPackage: selectedPkg,
                        accentColor: widget.accentColor,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text(
                  'Book Service',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
/// Phase 3: Interactive Multi-Service Booking Form
class ServiceBookingFormPage extends StatefulWidget {
  final ServiceVendor vendor;
  final ServicePackageOption selectedPackage;
  final Color accentColor;

  const ServiceBookingFormPage({
    super.key,
    required this.vendor,
    required this.selectedPackage,
    required this.accentColor,
  });

  @override
  State<ServiceBookingFormPage> createState() => _ServiceBookingFormPageState();
}

class _ServiceBookingFormPageState extends State<ServiceBookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _promoController = TextEditingController();
  String _appliedPromoCode = '';
  String _promoLabel = '';
  int _promoDiscount = 0;
  bool _isApplyingPromo = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  String _selectedSlot = 'Evening (6:00 PM - 11:00 PM)';
  int _guestCount = 100;
  bool _isSubmitting = false;
  List<String> _bookedSlots = [];
  bool _isCheckingAvailability = false;

  bool _isSlotUnavailable(String slot) {
    if (_bookedSlots.contains(slot)) return true;
    if (_bookedSlots.contains('Full Day (24 Hours)')) return true;
    if (slot == 'Full Day (24 Hours)' && _bookedSlots.isNotEmpty) return true;
    return false;
  }

  Future<void> _checkAvailability() async {
    setState(() => _isCheckingAvailability = true);
    try {
      final response = await http.get(
        Uri.parse(
          'http://127.0.0.1:8000/api/service-bookings/availability/${widget.vendor.id}?event_date=$_formattedDate',
        ),
      );
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        final List<dynamic> taken = data['booked_slots'] ?? [];
        setState(() {
          _bookedSlots = taken.map((e) => e.toString()).toList();
          // Auto-switch selected slot if the current one is already taken
          if (_isSlotUnavailable(_selectedSlot)) {
            final available = _timeSlots.where((s) => !_isSlotUnavailable(s)).toList();
            if (available.isNotEmpty) {
              _selectedSlot = available.first;
            }
          }
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isCheckingAvailability = false);
    }
  }
  String _selectedPaymentMethod = 'UPI';
  bool _payAdvanceOnly = false; // false = 100% Full Payment, true = 30% Advance

  static const List<String> _paymentMethods = ['UPI', 'Credit / Debit Card', 'NetBanking'];

  int get _payableNow => _payAdvanceOnly
      ? (_calculatedTotal * 0.30).round()
      : _calculatedTotal;

  static const List<String> _timeSlots = [
    'Morning (9:00 AM - 2:00 PM)',
    'Evening (6:00 PM - 11:00 PM)',
    'Full Day (24 Hours)',
  ];

  bool get _isPerPlate =>
      widget.selectedPackage.unit.toLowerCase().contains('plate');

  int get _calculatedTotal => _isPerPlate
      ? widget.selectedPackage.price * _guestCount
      : widget.selectedPackage.price;
  int get _finalTotal => (_calculatedTotal - _promoDiscount).clamp(0, _calculatedTotal);

  

  String get _formattedDate =>
      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    
    if (widget.vendor.categoryTitle == 'Function Halls') {
      _locationController.text = widget.vendor.location;
    }
    _checkAvailability();
  }
  Future<void> _applyPromoCode() async {
    final code = _promoController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() => _isApplyingPromo = true);
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/promo/validate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code, 'amount': _calculatedTotal}),
      );
      final data = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200 && data['valid'] == true) {
        setState(() {
          _appliedPromoCode = data['code'] ?? code;
          _promoLabel = data['label'] ?? 'Promo Applied';
          _promoDiscount = data['discount'] ?? 0;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 Applied $_appliedPromoCode: Saved ₹$_promoDiscount!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _appliedPromoCode = '';
          _promoLabel = '';
          _promoDiscount = 0;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['detail']?.toString() ?? 'Invalid promo code'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not validate promo code.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isApplyingPromo = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
    _checkAvailability();
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login before booking.')),
        );
        return;
      }

      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/service-bookings'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'vendor_id': widget.vendor.id,
          'vendor_name': widget.vendor.name,
          'category_title': widget.vendor.categoryTitle,
          'package_name': widget.selectedPackage.name,
          'customer_name': _nameController.text.trim(),
          'customer_phone': _phoneController.text.trim(),
          'event_date': _formattedDate,
          'time_slot': _selectedSlot,
          'guest_count': _guestCount,
          'event_location': _locationController.text.trim(),
          'special_notes': _notesController.text.trim(),
          'total_amount': _calculatedTotal,
          'promo_code': _appliedPromoCode,
          'payment_method': _selectedPaymentMethod,
          'amount_paid': _payableNow,
        }),
      );

      final result = jsonDecode(response.body);
      if (!mounted) return;

      if (response.statusCode == 200) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Service Booked! 🎉'),
            content: Text(
              'Booking Ref: ${result['booking_id']}\n'
              'Transaction Ref: ${result['transaction_ref']}\n'
              'Service: ${widget.vendor.name}\n'
              'Package: ${widget.selectedPackage.name}\n'
              'Date: $_formattedDate\n'
              'Payment Mode: $_selectedPaymentMethod (${result['payment_status'] ?? 'Paid'})\n'
              'Amount Paid Now: ₹${result['amount_paid'] ?? _payableNow}\n'
              'Total Package Value: ₹$_finalTotal',
            ),
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.accentColor,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['detail']?.toString() ?? 'Could not complete booking.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not connect to EventSphere server.')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Complete Your Booking'),
        backgroundColor: widget.accentColor,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selected Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.vendor.categoryTitle.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: widget.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.vendor.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Package: ${widget.selectedPackage.name} (₹${widget.selectedPackage.price} ${widget.selectedPackage.unit})',
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                'Event Schedule & Guests',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Date Picker Tile
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: Icon(Icons.calendar_today, color: widget.accentColor),
                  title: const Text('Event Date'),
                  subtitle: Text(
                    _formattedDate,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: TextButton(
                    onPressed: _pickDate,
                    child: const Text('Change'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const SizedBox(height: 8),
              // Live Availability Indicator
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _bookedSlots.isEmpty
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _bookedSlots.isEmpty
                        ? Colors.green.shade200
                        : Colors.orange.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isCheckingAvailability
                          ? Icons.sync
                          : (_bookedSlots.isEmpty
                              ? Icons.check_circle_outline
                              : Icons.info_outline),
                      size: 16,
                      color: _bookedSlots.isEmpty ? Colors.green : Colors.orange.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _isCheckingAvailability
                            ? 'Checking live slot availability...'
                            : (_bookedSlots.isEmpty
                                ? 'All time slots available on $_formattedDate'
                                : 'Booked on $_formattedDate: ${_bookedSlots.join(", ")}'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _bookedSlots.isEmpty
                              ? Colors.green.shade800
                              : Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Time Slot Dropdown (disables booked slots)
              DropdownButtonFormField<String>(
                value: _selectedSlot,
                decoration: InputDecoration(
                  labelText: 'Preferred Time Slot',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: _timeSlots.map((slot) {
                  final taken = _isSlotUnavailable(slot);
                  return DropdownMenuItem(
                    value: slot,
                    enabled: !taken,
                    child: Text(
                      taken ? '$slot (Booked)' : slot,
                      style: TextStyle(
                        color: taken ? Colors.grey : Colors.black87,
                        decoration: taken ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null && !_isSlotUnavailable(val)) {
                    setState(() => _selectedSlot = val);
                  }
                },
              ),

              // Time Slot Dropdown
              
              const SizedBox(height: 12),

              // Guest Count Adjuster
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Row(
                  children: [
                    Icon(Icons.groups, color: widget.accentColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isPerPlate
                                ? 'Number of Plates / Guests'
                                : 'Expected Guest Count',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (_isPerPlate)
                            Text(
                              '₹${widget.selectedPackage.price} × $_guestCount plates',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _guestCount > 10
                          ? () => setState(() => _guestCount -= 10)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$_guestCount',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _guestCount += 10),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                'Contact & Venue Details',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) => (v == null || v.trim().length < 8)
                    ? 'Enter a valid phone number'
                    : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Event Venue / Address',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter the event address'
                    : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Special Requirements (Menu, Theme, Timing...)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Promo Code & Offers',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promoController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'WELCOME10, WEDDING20, FEST500',
                        prefixIcon: Icon(Icons.local_offer_outlined, color: widget.accentColor),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    ),
                    onPressed: _isApplyingPromo ? null : _applyPromoCode,
                    child: _isApplyingPromo
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Apply'),
                  ),
                ],
              ),
              if (_promoDiscount > 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_appliedPromoCode ($_promoLabel)',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        '- ₹$_promoDiscount',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const SizedBox(height: 20),
              const Text(
                'Payment Plan & Method',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Full vs 30% Advance Toggle
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text('Full Pay (₹$_finalTotal)')),
                      selected: !_payAdvanceOnly,
                      selectedColor: widget.accentColor,
                      labelStyle: TextStyle(
                        color: !_payAdvanceOnly ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => setState(() => _payAdvanceOnly = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(
                        child: Text('30% Advance (₹${(_finalTotal* 0.30).round()})'),
                      ),
                      selected: _payAdvanceOnly,
                      selectedColor: widget.accentColor,
                      labelStyle: TextStyle(
                        color: _payAdvanceOnly ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => setState(() => _payAdvanceOnly = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Payment Method Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedPaymentMethod,
                decoration: InputDecoration(
                  labelText: 'Payment Method',
                  prefixIcon: Icon(Icons.account_balance_wallet, color: widget.accentColor),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: _paymentMethods
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPaymentMethod = val);
                },
              ),

              // Total Price & Confirm Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Estimated Total',
                      style: TextStyle(fontSize: 15, color: Colors.black54),
                    ),
                    Text(
                      '₹$_finalTotal',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: widget.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.accentColor,
                  ),
                  onPressed: _isSubmitting ? null : _submitBooking,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Confirm Booking',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}