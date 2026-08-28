import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../navigation/main_navigation_screen.dart';

class DeliveryTrackingScreen extends StatefulWidget {
  final String orderId;
  final String orderDate;
  final String expectedSlot;
  final int totalItems;
  final double totalAmount;
  final String deliveryAddress;

  const DeliveryTrackingScreen({
    super.key,
    this.orderId = '#ORD20240518001',
    this.orderDate = '18 May 2024, 10:30 AM',
    this.expectedSlot = '19 May 2024, Morning 9 AM - 11 AM',
    this.totalItems = 3,
    this.totalAmount = 100.0,
    this.deliveryAddress = '101, Green Vihar Society, Viman Nagar, Pune - 411014',
  });

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  final int _currentStep = 1; // 1: Confirmed, 2: Processing, 3: Out for Delivery, 4: Delivered

  void _navigateToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const MainNavigationScreen(initialIndex: 0),
      ),
      (route) => false,
    );
  }

  void _showOrderDetailsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Order Details',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.orderId} • ${widget.orderDate}',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            const Divider(color: Color(0xFFEDE9DF), height: 1),
            const SizedBox(height: 12),

            // Items list
            _buildItemDetailRow('Tomato (Desi)', '1 kg', '₹24'),
            const SizedBox(height: 8),
            _buildItemDetailRow('Potato (Desi)', '2 kg', '₹56'),
            const SizedBox(height: 8),
            _buildItemDetailRow('Onion (Desi)', '1 kg', '₹20'),

            const SizedBox(height: 14),
            const Divider(color: Color(0xFFEDE9DF), height: 1),
            const SizedBox(height: 12),

            // Address & Payment
            Text(
              'Delivery Address:',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              widget.deliveryAddress,
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),
            Text(
              'Payment Mode: Paid via UPI (₹${widget.totalAmount.toStringAsFixed(0)})',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF136B3B)),
            ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF136B3B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text('Close Details', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDetailRow(String name, String qty, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$name ($qty)',
          style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF1F2421)),
        ),
        Text(
          price,
          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF1F2421)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _navigateToHome();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5), // Light warm natural theme
        appBar: AppBar(
          backgroundColor: const Color(0xFFFAF8F5),
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark, size: 24),
            onPressed: _navigateToHome,
          ),
          title: Text(
            'My Order',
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // Order Card (Faithfully matching the attached mockup)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Order ID & Date Header
                        Text(
                          'Order ${widget.orderId}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1F2421),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Placed on ${widget.orderDate}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Order Confirmed Banner
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFF136B3B),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order Confirmed',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF136B3B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'We are packing your fresh farm harvest',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // 2. Linear Stepper with Icons
                        _buildStepper(),

                        const SizedBox(height: 22),

                        // 3. Expected Delivery Date & Slot
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F8F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time_rounded, color: Color(0xFF136B3B), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Expected Delivery',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      widget.expectedSlot,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1F2421),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 4. Delivery Address
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                widget.deliveryAddress,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: AppColors.textDark,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),
                        const Divider(color: Color(0xFFEDE9DF), height: 1),
                        const SizedBox(height: 14),

                        // 5. Total Paid Summary
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Items',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              '${widget.totalItems} items',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Amount',
                              style: GoogleFonts.poppins(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1F2421),
                              ),
                            ),
                            Text(
                              '₹${widget.totalAmount.toStringAsFixed(0)}',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF136B3B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Delivery Rider Contact Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EE),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFF136B3B),
                          radius: 18,
                          child: Icon(Icons.delivery_dining_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Express Delivery Partner',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF136B3B),
                                ),
                              ),
                              Text(
                                'Suresh Patil • Assigned & En Route',
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Calling delivery partner Suresh Patil...')),
                            );
                          },
                          icon: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF136B3B), size: 22),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Sticky Buttons: "Back to Home" and "View Details"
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
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _navigateToHome,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF136B3B), width: 1.5),
                            foregroundColor: const Color(0xFF136B3B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Back to Home',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF136B3B),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _showOrderDetailsSheet,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF136B3B),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Order Details',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
  }

  Widget _buildStepper() {
    final steps = [
      {'title': 'Confirmed', 'icon': Icons.check_rounded},
      {'title': 'Processing', 'icon': Icons.inventory_2_outlined},
      {'title': 'Out for\nDelivery', 'icon': Icons.local_shipping_outlined},
      {'title': 'Delivered', 'icon': Icons.done_all_rounded},
    ];

    return Column(
      children: [
        Row(
          children: List.generate(steps.length * 2 - 1, (index) {
            if (index.isOdd) {
              final stepIndex = (index - 1) ~/ 2;
              final isPassed = _currentStep > stepIndex + 1;
              return Expanded(
                child: Container(
                  height: 2,
                  color: isPassed ? const Color(0xFF136B3B) : const Color(0xFFE0E0E0),
                ),
              );
            }

            final stepIndex = index ~/ 2;
            final isCurrentOrPassed = _currentStep >= stepIndex + 1;

            return Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrentOrPassed ? const Color(0xFF136B3B) : const Color(0xFFF5F5F5),
                border: Border.all(
                  color: isCurrentOrPassed ? const Color(0xFF136B3B) : const Color(0xFFCCCCCC),
                  width: 1.5,
                ),
              ),
              child: Icon(
                steps[stepIndex]['icon'] as IconData,
                size: 14,
                color: isCurrentOrPassed ? Colors.white : const Color(0xFF888888),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(steps.length, (index) {
            final isCurrentOrPassed = _currentStep >= index + 1;
            return SizedBox(
              width: 64,
              child: Text(
                steps[index]['title'] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  height: 1.2,
                  fontWeight: isCurrentOrPassed ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrentOrPassed ? const Color(0xFF136B3B) : AppColors.textMuted,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
