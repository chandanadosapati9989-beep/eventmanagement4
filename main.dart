import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'my_bookings_page.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'service_booking_pages.dart';
import 'provider_admin_page.dart';
import 'notifications_page.dart';
import 'budget_planner_page.dart';
import 'saved_services_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('access_token');
  final refreshToken = prefs.getString('refresh_token');

  bool isLoggedIn = false;

  if (token != null && refreshToken != null) {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await prefs.setString('access_token', data['access_token']);
        await prefs.setString('refresh_token', data['refresh_token']);
        await prefs.setInt(
          'token_expiry',
          DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch,
        );
        isLoggedIn = true;
      }
    } catch (e) {
      isLoggedIn = false;
    }
  }

  if (!isLoggedIn) {
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('token_expiry');
  }

  runApp(EventSphereApp(isLoggedIn: isLoggedIn));
}

class EventSphereApp extends StatelessWidget {
  final bool isLoggedIn;

  const EventSphereApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => const LoginPage(),
      },
      title: 'EventSphere',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750E8),
        ),
        useMaterial3: true,
      ),
      home: isLoggedIn ? const HomePage() : const LoginPage(),
    );
  }
}

class BookingServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<String> subCategories;

  const BookingServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.subCategories,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<dynamic>> eventsFuture;
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';
  String selectedCategory = 'All';
  int _selectedNavIndex = 0;
  int _unreadNotifications = 0;
  String _userRole = 'customer';
  final PageController _servicePageController = PageController(viewportFraction: 0.78);
  int _currentServiceSlide = 0;

  static const List<BookingServiceItem> _bookingServices = [
    BookingServiceItem(
      title: 'Function Halls',
      subtitle: 'Marriage, Birthday & Banquet',
      icon: Icons.location_city_rounded,
      accentColor: Color(0xFF6750E8),
      subCategories: [
        'All Venues',
        'Marriage Halls',
        'Birthday Halls',
        'Engagement Venues',
        'Conference Halls',
      ],
    ),
    BookingServiceItem(
      title: 'Food & Catering',
      subtitle: 'Veg, Non-Veg & Bulk Menus',
      icon: Icons.restaurant_menu_rounded,
      accentColor: Color(0xFFE86A33),
      subCategories: [
        'All Catering',
        'Wedding Catering',
        'Birthday Packages',
        'Pure Veg Menus',
        'Non-Veg Feasts',
      ],
    ),
    BookingServiceItem(
      title: 'Decoration',
      subtitle: 'Stage, Floral & Theme Decor',
      icon: Icons.celebration_rounded,
      accentColor: Color(0xFFD83F87),
      subCategories: [
        'All Decor',
        'Wedding Stage',
        'Birthday Themes',
        'Floral & Mandap',
        'Lighting & Entry',
      ],
    ),
    BookingServiceItem(
      title: 'Photography',
      subtitle: 'Candid, Drone & Cinematic',
      icon: Icons.camera_alt_rounded,
      accentColor: Color(0xFF00897B),
      subCategories: [
        'All Shoots',
        'Wedding Photo & Video',
        'Pre-Wedding Shoots',
        'Birthday Candid',
        'Cinematic Reels',
      ],
    ),
    BookingServiceItem(
      title: 'Entertainment',
      subtitle: 'DJ, Live Band & Anchors',
      icon: Icons.music_note_rounded,
      accentColor: Color(0xFF3949AB),
      subCategories: [
        'All Artists',
        'DJs & Sound',
        'Live Music Bands',
        'Event Anchors',
        'Dance Performers',
      ],
    ),
    BookingServiceItem(
      title: 'More Services',
      subtitle: 'Hotels, Travel, Makeup & Packages',
      icon: Icons.grid_view_rounded,
      accentColor: Color(0xFF8E24AA),
      subCategories: [
        'All Extras',
        'Guest Hotels',
        'Wedding Cars & Buses',
        'Bridal Makeup & Mehendi',
        'Full Event Planners',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    eventsFuture = fetchEvents();
    _fetchUnreadCount();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _servicePageController.dispose();
    super.dispose();
  }
  

  Future<List<dynamic>> fetchEvents() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/events'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['events'] as List<dynamic>;
    } else {
      throw Exception('Failed to load events');
    }
  }

  Future<void> _fetchUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final savedRole = prefs.getString('user_role') ?? 'customer';
      if (mounted && _userRole != savedRole) {
        setState(() => _userRole = savedRole);
      }
      if (token == null) return;

      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/api/notifications'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _unreadNotifications = data['unread_count'] ?? 0;
        });
      }
    } catch (_) {}
  }

  void _copyPromoCode(String code, String offer) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A124B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text('🎟️ Copied "$code" ($offer) — Paste at checkout!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 840;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16103C),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Color(0xFF16103C),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'EventSphere',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, size: 12, color: Color(0xFFFFCC80)),
                  SizedBox(width: 3),
                  Text(
                    'Hyderabad',
                    style: TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_userRole == 'provider' || _userRole == 'admin')
            IconButton(
              icon: Icon(
                _userRole == 'admin'
                    ? Icons.admin_panel_settings_outlined
                    : Icons.storefront_outlined,
              ),
              tooltip: _userRole == 'admin'
                  ? 'Admin & Provider Hub'
                  : 'Provider Studio',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProviderAdminPage(userRole: _userRole),
                  ),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: 'Smart Budget Planner',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BudgetPlannerPage(
                    bookingServices: _bookingServices,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: Badge(
              isLabelVisible: _unreadNotifications > 0,
              label: Text('$_unreadNotifications'),
              child: const Icon(Icons.notifications_none_rounded, size: 25),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsPage(),
                ),
              ).then((_) => _fetchUnreadCount());
            },
          ),
          IconButton(
            icon: const Icon(Icons.confirmation_num_outlined),
            tooltip: 'My Bookings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyBookingsPage()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Logout',
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('access_token');
                await prefs.remove('refresh_token');
                await prefs.remove('token_expiry');
                await prefs.remove('user_role');

                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            eventsFuture = fetchEvents();
          });
          await _fetchUnreadCount();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dark-Luxe Gradient Hero Header + Floating Search Bar
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF16103C),
                          Color(0xFF352396),
                          Color(0xFF6750E8),
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Plan & Book Everything,',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Curated venues, royal catering, stage decor & live tickets in Hyderabad ✨',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Tap-to-Copy Promo Strip
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _promoPill('WELCOME10', '10% Off First Order'),
                                  _promoPill('WEDDING20', '20% Off Bundles'),
                                  _promoPill('FEST500', 'Flat ₹500 Off'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Overlapping Floating Search Bar
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -24,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF16103C).withValues(alpha: 0.12),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value.toLowerCase().trim();
                              });
                            },
                            decoration: InputDecoration(
                              hintText:
                                  'Search function halls, catering, stage decor, or live events...',
                              hintStyle: const TextStyle(fontSize: 14),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: Color(0xFF6750E8),
                                size: 24,
                              ),
                              suffixIcon: searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          searchQuery = '';
                                        });
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(vertical: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Main Centered Content Body
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Featured Combo Banner + Quick Planning Actions
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: _buildHeroComboBanner(context)),
                              const SizedBox(width: 16),
                              Expanded(flex: 2, child: _buildQuickActionPanel(context)),
                            ],
                          )
                        else ...[
                          _buildHeroComboBanner(context),
                          const SizedBox(height: 12),
                          _buildQuickActionPanel(context),
                        ],

                        const SizedBox(height: 26),

                        // 6 Core Booking Services Grid
                        // 6 Core Booking Services — Interactive Sliding Carousel
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Book Event Services',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF17133B),
                                  ),
                                ),
                                Text(
                                  'Swipe or slide to explore 6 curated categories',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF6750E8),
                                  ),
                                  onPressed: _currentServiceSlide > 0
                                      ? () {
                                          _servicePageController.previousPage(
                                            duration: const Duration(milliseconds: 350),
                                            curve: Curves.easeOutCubic,
                                          );
                                        }
                                      : null,
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF6750E8),
                                  ),
                                  onPressed: _currentServiceSlide < _bookingServices.length - 1
                                      ? () {
                                          _servicePageController.nextPage(
                                            duration: const Duration(milliseconds: 350),
                                            curve: Curves.easeOutCubic,
                                          );
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        SizedBox(
                          height: 192,
                          child: PageView.builder(
                            controller: _servicePageController,
                            itemCount: _bookingServices.length,
                            onPageChanged: (index) {
                              setState(() => _currentServiceSlide = index);
                            },
                            itemBuilder: (context, index) {
                              final service = _bookingServices[index];
                              final isActive = index == _currentServiceSlide;
                              return AnimatedScale(
                                scale: isActive ? 1.0 : 0.93,
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                                child: _buildSlidingServiceCard(
                                  context,
                                  service,
                                  index,
                                  isActive,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Animated Slide Indicator Dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_bookingServices.length, (i) {
                            final active = i == _currentServiceSlide;
                            return GestureDetector(
                              onTap: () {
                                _servicePageController.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                height: 7,
                                width: active ? 24 : 7,
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFF6750E8)
                                      : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          }),
                        ),

                        
                        
                        const SizedBox(height: 28),

                        // Occasion Quick Bundles
                        const Text(
                          'Shop by Occasion',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF17133B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 98,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildOccasionCard(
                                context,
                                emoji: '💍',
                                title: 'Weddings',
                                subtitle: 'Halls, Food & Decor',
                                color: const Color(0xFFFFF0F5),
                                borderColor: const Color(0xFFF8BBD0),
                                targetService: _bookingServices[0],
                              ),
                              _buildOccasionCard(
                                context,
                                emoji: '🎂',
                                title: 'Birthdays',
                                subtitle: 'Party Halls & Themes',
                                color: const Color(0xFFFFF8E7),
                                borderColor: const Color(0xFFFFE082),
                                targetService: _bookingServices[2],
                              ),
                              _buildOccasionCard(
                                context,
                                emoji: '🏢',
                                title: 'Corporate',
                                subtitle: 'Conferences & Lunch',
                                color: const Color(0xFFEBF3FF),
                                borderColor: const Color(0xFFBBDEFB),
                                targetService: _bookingServices[0],
                              ),
                              _buildOccasionCard(
                                context,
                                emoji: '🎓',
                                title: 'College Fests',
                                subtitle: 'Sound, Stage & Tickets',
                                color: const Color(0xFFEDE9FE),
                                borderColor: const Color(0xFFD1C4E9),
                                targetService: _bookingServices[4],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Existing Public & College Events Section
                        const Text(
                          'Upcoming Public & College Events',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF17133B),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            CategoryChip(
                              icon: Icons.apps,
                              label: 'All',
                              selected: selectedCategory == 'All',
                              onTap: () => setState(() => selectedCategory = 'All'),
                            ),
                            CategoryChip(
                              icon: Icons.music_note,
                              label: 'Music',
                              selected: selectedCategory == 'Music',
                              onTap: () => setState(() => selectedCategory = 'Music'),
                            ),
                            CategoryChip(
                              icon: Icons.computer,
                              label: 'Technology',
                              selected: selectedCategory == 'Technology',
                              onTap: () =>
                                  setState(() => selectedCategory = 'Technology'),
                            ),
                            CategoryChip(
                              icon: Icons.school,
                              label: 'College',
                              selected: selectedCategory == 'College',
                              onTap: () => setState(() => selectedCategory = 'College'),
                            ),
                            CategoryChip(
                              icon: Icons.sports_soccer,
                              label: 'Sports',
                              selected: selectedCategory == 'Sports',
                              onTap: () => setState(() => selectedCategory = 'Sports'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        FutureBuilder<List<dynamic>>(
                          future: eventsFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            if (snapshot.hasError) {
                              return Column(
                                children: [
                                  const Text(
                                    'Could not load events. Check that your backend is running.',
                                  ),
                                  const SizedBox(height: 8),
                                  FilledButton(
                                    onPressed: () {
                                      setState(() {
                                        eventsFuture = fetchEvents();
                                      });
                                    },
                                    child: const Text('Try Again'),
                                  ),
                                ],
                              );
                            }

                            final allEvents = snapshot.data ?? [];

                            final events = allEvents.where((event) {
                              final title = event['title'].toString().toLowerCase();
                              final location = event['location'].toString().toLowerCase();
                              final category =
                                  event['category']?.toString().toLowerCase() ?? '';

                              final matchesSearch = title.contains(searchQuery) ||
                                  location.contains(searchQuery);

                              final matchesCategory = selectedCategory == 'All' ||
                                  category == selectedCategory.toLowerCase();

                              return matchesSearch && matchesCategory;
                            }).toList();

                            if (events.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text('No matching events available.'),
                              );
                            }

                            return Column(
                              children: events.map((event) {
                                final eventMap = event as Map<String, dynamic>;
                                final int price =
                                    int.tryParse(eventMap['price'].toString()) ?? 0;

                                return EventCard(
                                  eventId: int.parse(eventMap['id'].toString()),
                                  emoji: eventMap['emoji']?.toString() ?? '🎉',
                                  title: eventMap['title']?.toString() ?? 'Event',
                                  date: eventMap['date']?.toString() ?? '',
                                  location: eventMap['location']?.toString() ?? '',
                                  price: price == 0 ? 'Free' : '₹$price',
                                  color: const Color(0xFFE7DFFF),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: _selectedNavIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedNavIndex = index);
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MyBookingsPage()),
            ).then((_) => setState(() => _selectedNavIndex = 0));
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SavedServicesPage()),
            ).then((_) => setState(() => _selectedNavIndex = 0));
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            ).then((_) => setState(() => _selectedNavIndex = 0));
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_num_outlined),
            selectedIcon: Icon(Icons.confirmation_num),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _promoPill(String code, String label) {
    return GestureDetector(
      onTap: () => _copyPromoCode(code, label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_offer, size: 13, color: Color(0xFFFFCC80)),
            const SizedBox(width: 6),
            Text(
              '$code: ',
              style: const TextStyle(
                color: Color(0xFFFFCC80),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.copy, size: 12, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroComboBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A35C7), Color(0xFF7E57C2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6750E8).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB74D),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ALL-IN-ONE PACKAGES',
                    style: TextStyle(
                      color: Color(0xFF16103C),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Planning a Wedding or Grand Party?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bundle Hall + Catering + Decor & save up to 20% with WEDDING20',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4A35C7),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ServiceCategoryPage(
                          service: _bookingServices[5],
                          initialSubCategory: 'Full Event Planners',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text(
                    'Explore Combos',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Text('🎊', style: TextStyle(fontSize: 56)),
        ],
      ),
    );
  }

  Widget _buildQuickActionPanel(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _quickActionCard(
            icon: Icons.calculate_rounded,
            color: const Color(0xFF00897B),
            title: 'Budget Planner',
            subtitle: 'Estimate event cost',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BudgetPlannerPage(
                    bookingServices: _bookingServices,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickActionCard(
            icon: Icons.qr_code_2_rounded,
            color: const Color(0xFFE86A33),
            title: 'Passes & RSVPs',
            subtitle: 'Receipts & guest list',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyBookingsPage()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.5,
                color: Color(0xFF17133B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlidingServiceCard(
    BuildContext context,
    BookingServiceItem service,
    int index,
    bool isActive,
  ) {
    const emojis = ['🏛️', '🍛', '💐', '📸', '🎧', '👑'];
    const startingTags = [
      'From ₹25,000',
      'From ₹450/plate',
      'From ₹12,000',
      'From ₹45,000',
      'From ₹18,000',
      'Combos & Fleet',
    ];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceCategoryPage(service: service),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              service.accentColor,
              Color.lerp(service.accentColor, const Color(0xFF16103C), 0.35)!,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: service.accentColor.withValues(alpha: 0.38),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Stack(
          children: [
            // Oversized decorative emoji watermark
            Positioned(
              right: -6,
              bottom: -8,
              child: Opacity(
                opacity: 0.22,
                child: Text(
                  emojis[index % emojis.length],
                  style: const TextStyle(fontSize: 82),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        service.icon,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        startingTags[index % startingTags.length],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            service.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Book',
                                style: TextStyle(
                                  color: service.accentColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: service.accentColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildOccasionCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required Color borderColor,
    required BookingServiceItem targetService,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceCategoryPage(service: targetService),
          ),
        );
      },
      child: Container(
        width: 175,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: Color(0xFF17133B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.black54,
                    ),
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

class CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(
        icon,
        size: 18,
        color: selected ? Colors.white : const Color(0xFF6750E8),
      ),
      label: Text(label),
      backgroundColor: selected ? const Color(0xFF6750E8) : Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? const Color(0xFF6750E8) : Colors.grey.shade200,
      ),
      onPressed: onTap,
    );
  }
}

class EventCard extends StatelessWidget {
  final int eventId;
  final String emoji;
  final String title;
  final String date;
  final String location;
  final String price;
  final Color color;

  const EventCard({
    super.key,
    required this.eventId,
    required this.emoji,
    required this.title,
    required this.date,
    required this.location,
    required this.price,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, const Color(0xFFD5C8FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 66)),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16103C),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      price,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    color: Color(0xFF6750E8),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17133B),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF6750E8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EventDetailsPage(
                            eventId: eventId,
                            emoji: emoji,
                            title: title,
                            date: date,
                            location: location,
                            price: price,
                            color: color,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'View Event & Book Tickets',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EventDetailsPage extends StatefulWidget {
  final int eventId;
  final String emoji;
  final String title;
  final String date;
  final String location;
  final String price;
  final Color color;

  const EventDetailsPage({
    super.key,
    required this.eventId,
    required this.emoji,
    required this.title,
    required this.date,
    required this.location,
    required this.price,
    required this.color,
  });

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  widget.emoji,
                  style: const TextStyle(fontSize: 90),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading:
                  const Icon(Icons.calendar_month, color: Color(0xFF6750E8)),
              title: const Text('Date'),
              subtitle: Text(widget.date),
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: Color(0xFF6750E8)),
              title: const Text('Location'),
              subtitle: Text(widget.location),
            ),
            ListTile(
              leading:
                  const Icon(Icons.currency_rupee, color: Color(0xFF6750E8)),
              title: const Text('Ticket Price'),
              subtitle: Text(widget.price),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6750E8),
                ),
                onPressed: () async {
                  final nameController = TextEditingController();
                  int tickets = 1;
                  final customerName = await showDialog<String>(
                    context: context,
                    builder: (dialogContext) {
                      return StatefulBuilder(
                        builder: (context, setDialogState) {
                          return AlertDialog(
                            title: const Text('Book Tickets'),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Your name',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Text('Tickets:'),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: tickets > 1
                                          ? () =>
                                              setDialogState(() => tickets--)
                                          : null,
                                      icon: const Icon(Icons.remove),
                                    ),
                                    Text('$tickets'),
                                    IconButton(
                                      onPressed: tickets < 10
                                          ? () =>
                                              setDialogState(() => tickets++)
                                          : null,
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  if (nameController.text.trim().isEmpty) {
                                    return;
                                  }
                                  Navigator.pop(
                                    dialogContext,
                                    nameController.text.trim(),
                                  );
                                },
                                child: const Text('Continue'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );

                  if (customerName == null) {
                    nameController.dispose();
                    return;
                  }

                  try {
                    final prefs = await SharedPreferences.getInstance();
                    if (!context.mounted) return;

                    final token = prefs.getString('access_token');

                    if (token == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please login before booking.'),
                        ),
                      );
                      return;
                    }

                    final response = await http.post(
                      Uri.parse('http://127.0.0.1:8000/api/bookings'),
                      headers: {
                        'Content-Type': 'application/json',
                        'Authorization': 'Bearer $token',
                      },
                      body: jsonEncode({
                        'event_id': widget.eventId,
                        'customer_name': customerName,
                        'tickets': tickets,
                      }),
                    );

                    final result = jsonDecode(response.body);

                    if (!context.mounted) return;

                    if (response.statusCode == 200 &&
                        result['message'] == 'Booking successful!') {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Booking Confirmed! 🎉'),
                          content: Text(
                            'Event: ${widget.title}\n'
                            'Name: $customerName\n'
                            'Tickets: $tickets\n'
                            'Booking ID: ${result['booking_id']}',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Done'),
                            ),
                          ],
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result['detail']?.toString() ??
                                result['error']?.toString() ??
                                'Booking failed. Please try again.',
                          ),
                        ),
                      );
                    }
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Could not connect to the booking server.'),
                      ),
                    );
                  } finally {
                    nameController.dispose();
                  }
                },
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}