import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/cart_manager.dart';
import '../address/select_address_screen.dart';
import '../address/select_delivery_slot_screen.dart';
import '../navigation/main_navigation_screen.dart';
import '../orders/delivery_tracking_screen.dart';
import '../../core/services/api_service.dart';

import '../../core/state/auth_manager.dart';

class PaymentMethodModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isUpi;

  const PaymentMethodModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.isUpi = false,
  });
}

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final AddressModel? address;
  final DeliverySlotModel? slot;
  final VoidCallback? onPaymentSuccess;

  const PaymentScreen({
    super.key,
    this.totalAmount = 100.0,
    this.address,
    this.slot,
    this.onPaymentSuccess,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedPaymentIndex = 0; // Default to UPI matching screenshot

  final List<PaymentMethodModel> _paymentMethods = [
    const PaymentMethodModel(
      id: 'upi',
      title: 'UPI',
      subtitle: 'Google Pay, PhonePe, Paytm, BHIM',
      icon: Icons.qr_code_rounded,
      iconColor: Color(0xFF136B3B),
      isUpi: true,
    ),
    const PaymentMethodModel(
      id: 'cards',
      title: 'Debit / Credit Card',
      subtitle: 'Visa, MasterCard, RuPay, Maestro',
      icon: Icons.credit_card_rounded,
      iconColor: Color(0xFF1976D2),
    ),
    const PaymentMethodModel(
      id: 'netbanking',
      title: 'Net Banking',
      subtitle: 'All Major Indian Banks Supported',
      icon: Icons.account_balance_rounded,
      iconColor: Color(0xFF455A64),
    ),
    const PaymentMethodModel(
      id: 'wallets',
      title: 'Wallets (Paytm / PhonePe)',
      subtitle: 'Instant One-Click Wallet Checkout',
      icon: Icons.account_balance_wallet_rounded,
      iconColor: Color(0xFF673AB7),
    ),
    const PaymentMethodModel(
      id: 'cod',
      title: 'Cash on Delivery',
      subtitle: 'Pay with cash or QR code on arrival',
      icon: Icons.payments_rounded,
      iconColor: Color(0xFF2E7D32),
    ),
  ];

  bool _isProcessing = false;
  String _confirmedOrderId = 'CORD-772195';

  Future<void> _processPayment() async {
    if (_isProcessing) return;
    
    setState(() {
      _isProcessing = true;
    });

    final selected = _paymentMethods[_selectedPaymentIndex];

    try {
      final items = CartManager.instance.items;
      final payload = {
        'darkstore_id': AuthManager.instance.darkstoreId,
        'items': items.map((item) => {
          'id': item.id,
          'name': item.name,
          'pack_size': item.packSize,
          'qty': item.quantity,
          'unit_price': item.unitPrice,
          'image_path': item.imagePath,
          'weight_per_unit': item.weightPerUnit,
        }).toList(),
        'delivery_address': widget.address?.formattedAddress ?? AuthManager.instance.userAddress,
        'delivery_slot': widget.slot?.displaySummary ?? 'Express 5-10 Min',
        'payment_method': selected.title,
        'total_amount': widget.totalAmount,
        'notes': 'Delivery to: ${widget.address?.formattedAddress ?? AuthManager.instance.userAddress} | Slot: ${widget.slot?.displaySummary ?? "Express 5-10 Min"}',
      };

      final orderRes = await ApiService().placeOrder(payload);
      if (orderRes != null && orderRes is Map && orderRes['data'] != null) {
        _confirmedOrderId = orderRes['data']['id']?.toString() ?? _confirmedOrderId;
      }
      
      if (!mounted) return;
      
      setState(() {
        _isProcessing = false;
      });

      _showSuccessDialog(selected.title);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: ${e.toString().replaceAll("Exception:", "").trim()}'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _showSuccessDialog(String paymentMethodTitle) {
    final darkstoreName = AuthManager.instance.darkstoreName;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF5EE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF136B3B), size: 50),
            ),
            const SizedBox(height: 16),
            Text(
              'Payment Successful!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Order #$_confirmedOrderId',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Paid ₹${widget.totalAmount.toStringAsFixed(0)} via $paymentMethodTitle',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF136B3B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '⚡ Order sent to $darkstoreName for packing!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMedium),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  CartManager.instance.clearCart();
                  if (widget.onPaymentSuccess != null) {
                    widget.onPaymentSuccess!();
                  }
                  final itemsList = CartManager.instance.items.map((c) => {
                    'name': c.name,
                    'pack_size': c.packSize,
                    'qty': c.quantity,
                    'unit': c.weightPerUnit,
                    'price': c.unitPrice,
                  }).toList();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeliveryTrackingScreen(
                        orderId: _confirmedOrderId,
                        orderDate: 'Today, ${TimeOfDay.now().format(context)}',
                        totalAmount: widget.totalAmount,
                        expectedSlot: widget.slot?.displaySummary ?? 'Express 5-10 Min',
                        totalItems: itemsList.length,
                        items: itemsList,
                        deliveryAddress: widget.address?.formattedAddress ?? AuthManager.instance.userAddress,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF136B3B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  'Track Live Order',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: TextButton(
                onPressed: () {
                  if (widget.onPaymentSuccess != null) {
                    widget.onPaymentSuccess!();
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainNavigationScreen(initialIndex: 0),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  'Back to Home',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: AppColors.textMedium,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
          'Make Payment',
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
                // Delivery Summary Pill (Compact)
                if (widget.address != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: Color(0xFF136B3B), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Delivering to ${widget.address!.tag} (${widget.address!.name})',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF136B3B),
                                ),
                              ),
                              Text(
                                widget.address!.formattedAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Section Title (Matching reference mockup)
                Text(
                  'Choose Payment Method',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2421),
                  ),
                ),

                const SizedBox(height: 12),

                // Payment Methods Container (Matching mockup enclosed list card)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      children: List.generate(_paymentMethods.length, (index) {
                        final method = _paymentMethods[index];
                        final isSelected = _selectedPaymentIndex == index;
                        final isLast = index == _paymentMethods.length - 1;

                        return Column(
                          children: [
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedPaymentIndex = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                color: isSelected
                                    ? const Color(0xFFEAF5EE).withValues(alpha: 0.6)
                                    : Colors.transparent,
                                child: Row(
                                  children: [
                                    // Custom Logo / Icon
                                    if (method.isUpi)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F8E9),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: const Color(0xFFC5E1A5)),
                                        ),
                                        child: Text(
                                          'UPI',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                            color: const Color(0xFF136B3B),
                                          ),
                                        ),
                                      )
                                    else
                                      Icon(
                                        method.icon,
                                        size: 22,
                                        color: isSelected ? const Color(0xFF136B3B) : method.iconColor,
                                      ),

                                    const SizedBox(width: 14),

                                    // Method Titles
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            method.title,
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                              color: const Color(0xFF1F2421),
                                            ),
                                          ),
                                          Text(
                                            method.subtitle,
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    // Radio Selection Indicator (Matching reference mockup)
                                    Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF136B3B)
                                              : const Color(0xFFBDBDBD),
                                          width: isSelected ? 6.5 : 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (!isLast)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: Color(0xFFF0ECE1),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),

          // Bottom Sticky Section (Matching reference mockup: Total Amount & Green Button)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Total Payable Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Payable',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2421),
                        ),
                      ),
                      Text(
                        '₹${widget.totalAmount.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF136B3B),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Prominent Pay Now Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF136B3B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isProcessing 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Make Payment',
                            style: GoogleFonts.poppins(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
    );
  }
}
