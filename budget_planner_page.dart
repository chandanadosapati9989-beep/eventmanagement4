import 'package:flutter/material.dart';
import 'main.dart';
import 'service_booking_pages.dart';

class BudgetPlannerPage extends StatefulWidget {
  final List<BookingServiceItem> bookingServices;

  const BudgetPlannerPage({
    super.key,
    required this.bookingServices,
  });

  @override
  State<BudgetPlannerPage> createState() => _BudgetPlannerPageState();
}

class _BudgetPlannerPageState extends State<BudgetPlannerPage> {
  String _selectedOccasion = 'Wedding';
  double _guestCount = 200;
  bool _isPremiumTier = false;

  // Toggleable service modules
  final Map<String, bool> _selectedModules = {
    'Function Halls': true,
    'Food & Catering': true,
    'Decoration': true,
    'Photography': true,
    'Entertainment': false,
  };

  static const List<String> _occasions = [
    'Wedding',
    'Birthday Party',
    'Corporate Event',
    'College Fest',
  ];

  // Base pricing rules (in INR)
  int _calculateModuleCost(String category) {
    final guests = _guestCount.round();
    final multiplier = _isPremiumTier ? 1.5 : 1.0;

    switch (category) {
      case 'Function Halls':
        int base = _selectedOccasion == 'Wedding'
            ? 85000
            : (_selectedOccasion == 'Birthday Party' ? 25000 : 40000);
        if (guests > 400) base += 25000;
        return (base * multiplier).round();

      case 'Food & Catering':
        int perPlate = _selectedOccasion == 'Wedding'
            ? 650
            : (_selectedOccasion == 'Birthday Party' ? 450 : 500);
        return (perPlate * guests * multiplier).round();

      case 'Decoration':
        int base = _selectedOccasion == 'Wedding'
            ? 35000
            : (_selectedOccasion == 'Birthday Party' ? 12000 : 20000);
        return (base * multiplier).round();

      case 'Photography':
        int base = _selectedOccasion == 'Wedding' ? 45000 : 20000;
        return (base * multiplier).round();

      case 'Entertainment':
        int base = _selectedOccasion == 'College Fest' ? 35000 : 18000;
        return (base * multiplier).round();

      default:
        return 0;
    }
  }

  int get _estimatedTotal {
    int sum = 0;
    _selectedModules.forEach((category, enabled) {
      if (enabled) {
        sum += _calculateModuleCost(category);
      }
    });
    return sum;
  }

  int get _perGuestCost {
    final guests = _guestCount.round();
    return guests > 0 ? (_estimatedTotal / guests).round() : 0;
  }

  void _openCategoryBooking(String categoryTitle) {
    final match = widget.bookingServices.where((s) => s.title == categoryTitle).toList();
    if (match.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceCategoryPage(service: match.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        title: const Text('Smart Budget Planner'),
        backgroundColor: const Color(0xFF6750E8),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live Total Estimate Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6750E8), Color(0xFF8C72F8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6750E8).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ESTIMATED EVENT BUDGET',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹$_estimatedTotal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_selectedOccasion • ${_guestCount.round()} Guests • ~₹$_perGuestCost / guest',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),
            const Text(
              '1. Select Occasion',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _occasions.map((occ) {
                final selected = _selectedOccasion == occ;
                return ChoiceChip(
                  label: Text(occ),
                  selected: selected,
                  selectedColor: const Color(0xFF6750E8),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedOccasion = occ),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '2. Expected Guest Count',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE7F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_guestCount.round()} Guests',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6750E8),
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _guestCount,
              min: 50,
              max: 1000,
              divisions: 19,
              activeColor: const Color(0xFF6750E8),
              label: '${_guestCount.round()}',
              onChanged: (val) => setState(() => _guestCount = val),
            ),

            const SizedBox(height: 12),
            const Text(
              '3. Package Tier',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Classic Standard (1x)')),
                    selected: !_isPremiumTier,
                    selectedColor: const Color(0xFF6750E8),
                    labelStyle: TextStyle(
                      color: !_isPremiumTier ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _isPremiumTier = false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Royal Luxury (1.5x)')),
                    selected: _isPremiumTier,
                    selectedColor: const Color(0xFF6750E8),
                    labelStyle: TextStyle(
                      color: _isPremiumTier ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _isPremiumTier = true),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),
            const Text(
              '4. Customize Services & Book',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ..._selectedModules.keys.map((category) {
              final isEnabled = _selectedModules[category] ?? false;
              final cost = _calculateModuleCost(category);

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: isEnabled
                        ? const Color(0xFF6750E8).withValues(alpha: 0.4)
                        : Colors.grey.shade200,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isEnabled,
                        activeColor: const Color(0xFF6750E8),
                        onChanged: (val) {
                          setState(() => _selectedModules[category] = val ?? false);
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              isEnabled ? 'Est. ₹$cost' : 'Excluded',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isEnabled ? const Color(0xFF6750E8) : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isEnabled)
                        TextButton(
                          onPressed: () => _openCategoryBooking(category),
                          child: const Text('Browse →'),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}