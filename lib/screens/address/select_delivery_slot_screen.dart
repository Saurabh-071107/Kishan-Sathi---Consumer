import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class DeliverySlotModel {
  final String dateLabel;
  final String fullDate;
  final String timeSlot;
  final bool isInstant;

  const DeliverySlotModel({
    required this.dateLabel,
    required this.fullDate,
    required this.timeSlot,
    this.isInstant = false,
  });

  String get displaySummary => '$dateLabel ($timeSlot)';
}

class SelectDeliverySlotScreen extends StatefulWidget {
  final DeliverySlotModel? initialSlot;

  const SelectDeliverySlotScreen({
    super.key,
    this.initialSlot,
  });

  @override
  State<SelectDeliverySlotScreen> createState() => _SelectDeliverySlotScreenState();
}

class _SelectDeliverySlotScreenState extends State<SelectDeliverySlotScreen> {
  int _selectedDateIndex = 0;
  int _selectedTimeIndex = 1; // Default to 9 AM - 11 AM matching screenshot

  final List<Map<String, String>> _dateSlots = [
    {'day': 'Today', 'date': '18 May'},
    {'day': 'Tomorrow', 'date': '19 May'},
    {'day': 'Tuesday', 'date': '20 May'},
    {'day': 'Wednesday', 'date': '21 May'},
  ];

  final List<Map<String, dynamic>> _timeSlots = [
    {'slot': '⚡ Express Delivery in 5 min', 'isInstant': true},
    {'slot': 'Morning 7:00 AM - 9:00 AM', 'isInstant': false},
    {'slot': 'Morning 9:00 AM - 11:00 AM', 'isInstant': false},
    {'slot': 'Afternoon 11:00 AM - 1:00 PM', 'isInstant': false},
    {'slot': 'Afternoon 1:00 PM - 3:00 PM', 'isInstant': false},
    {'slot': 'Evening 4:00 PM - 6:00 PM', 'isInstant': false},
    {'slot': 'Evening 6:00 PM - 8:00 PM', 'isInstant': false},
  ];

  @override
  void initState() {
    super.initState();
    // Default or passed slot selection
  }

  void _onConfirmSlot() {
    final selectedDate = _dateSlots[_selectedDateIndex];
    final selectedTime = _timeSlots[_selectedTimeIndex];

    final result = DeliverySlotModel(
      dateLabel: selectedDate['day']!,
      fullDate: selectedDate['date']!,
      timeSlot: selectedTime['slot'] as String,
      isInstant: selectedTime['isInstant'] == true,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5), // Light warm natural theme
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Select Delivery Slot',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1B241E),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                // 1. Horizontal Date Selection Row (Matching mockup top cards)
                SizedBox(
                  height: 72,
                  child: Row(
                    children: List.generate(_dateSlots.length, (index) {
                      final item = _dateSlots[index];
                      final isSelected = _selectedDateIndex == index;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index < _dateSlots.length - 1 ? 8 : 0,
                          ),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedDateIndex = index;
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFEAF5EE) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFEDE9DF),
                                  width: isSelected ? 1.6 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? const Color(0xFF136B3B).withValues(alpha: 0.08)
                                        : Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    item['day']!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      color: isSelected ? const Color(0xFF136B3B) : const Color(0xFF1F2421),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['date']!,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                      color: isSelected ? const Color(0xFF136B3B) : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 16),

                // 2. Vertical Time Slot List (Matching mockup cards)
                ...List.generate(_timeSlots.length, (index) {
                  final slot = _timeSlots[index];
                  final isSelected = _selectedTimeIndex == index;
                  final isInstant = slot['isInstant'] == true;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedTimeIndex = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFEAF5EE)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF136B3B)
                                : const Color(0xFFEDE9DF),
                            width: isSelected ? 1.6 : 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? const Color(0xFF136B3B).withValues(alpha: 0.06)
                                  : Colors.black.withValues(alpha: 0.02),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            if (isInstant)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(Icons.bolt_rounded, color: Color(0xFFE67A28), size: 20),
                              ),
                            Expanded(
                              child: Text(
                                slot['slot'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected
                                      ? const Color(0xFF136B3B)
                                      : const Color(0xFF1F2421),
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF136B3B),
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // 3. Bottom Sticky Confirm Slot Button
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _onConfirmSlot,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF136B3B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Confirm Slot',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
