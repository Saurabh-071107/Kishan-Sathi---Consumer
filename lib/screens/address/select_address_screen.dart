import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../payment/payment_screen.dart';
import 'select_delivery_slot_screen.dart';

class AddressModel {
  final String id;
  final String tag;
  final String name;
  final String addressLine;
  final String area;
  final String city;
  final String pincode;
  final String mobile;
  final IconData icon;

  const AddressModel({
    required this.id,
    required this.tag,
    required this.name,
    required this.addressLine,
    required this.area,
    required this.city,
    required this.pincode,
    required this.mobile,
    required this.icon,
  });

  String get formattedAddress => '$addressLine, $area, $city - $pincode';
}

class SelectAddressScreen extends StatefulWidget {
  final double totalAmount;
  final VoidCallback? onOrderCompleted;

  const SelectAddressScreen({
    super.key,
    this.totalAmount = 100.0,
    this.onOrderCompleted,
  });

  @override
  State<SelectAddressScreen> createState() => _SelectAddressScreenState();
}

class _SelectAddressScreenState extends State<SelectAddressScreen> {
  int _selectedAddressIndex = 0;
  DeliverySlotModel _selectedSlot = const DeliverySlotModel(
    dateLabel: 'Today',
    fullDate: '18 May',
    timeSlot: 'Morning 9:00 AM - 11:00 AM',
  );

  final List<AddressModel> _addresses = [
    const AddressModel(
      id: 'addr_1',
      tag: 'Home',
      name: 'Amit Sharma',
      addressLine: '101, Green Vihar Society',
      area: 'Viman Nagar',
      city: 'Pune',
      pincode: '411014',
      mobile: '9876543210',
      icon: Icons.home_rounded,
    ),
    const AddressModel(
      id: 'addr_2',
      tag: 'Office',
      name: 'Amit Sharma',
      addressLine: 'Office No. 204, City Plaza',
      area: 'FC Road',
      city: 'Pune',
      pincode: '411016',
      mobile: '9876543210',
      icon: Icons.business_rounded,
    ),
  ];

  Future<void> _openSelectSlotScreen() async {
    final newSlot = await Navigator.push<DeliverySlotModel>(
      context,
      MaterialPageRoute(
        builder: (context) => SelectDeliverySlotScreen(initialSlot: _selectedSlot),
      ),
    );

    if (!mounted) return;

    if (newSlot != null) {
      setState(() {
        _selectedSlot = newSlot;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delivery slot updated: ${newSlot.displaySummary}'),
          backgroundColor: const Color(0xFF136B3B),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showAddNewAddressSheet() {
    final nameController = TextEditingController(text: 'Amit Sharma');
    final flatController = TextEditingController();
    final areaController = TextEditingController();
    final pincodeController = TextEditingController(text: '411038');
    final mobileController = TextEditingController(text: '9876543210');
    String selectedTag = 'Home';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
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
                  'Add New Delivery Address',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 14),

                // Address Tag Selector
                Row(
                  children: ['Home', 'Office', 'Other'].map((tag) {
                    final isSelected = selectedTag == tag;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tag),
                        selected: isSelected,
                        selectedColor: const Color(0xFFEAF5EE),
                        backgroundColor: Colors.white,
                        labelStyle: GoogleFonts.poppins(
                          color: isSelected ? const Color(0xFF136B3B) : AppColors.textDark,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12.5,
                        ),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFEDE9DF),
                        ),
                        onSelected: (val) {
                          if (val) setModalState(() => selectedTag = tag);
                        },
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Name & Mobile Fields
                TextField(
                  controller: nameController,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: '10-digit Mobile Number',
                    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                // Flat/House & Area Fields
                TextField(
                  controller: flatController,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Flat, House No., Building Name',
                    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: areaController,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Area, Street, Landmark',
                    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: pincodeController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(fontSize: 13.5),
                  decoration: InputDecoration(
                    labelText: 'Pincode (e.g. 411038)',
                    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (flatController.text.trim().isEmpty || areaController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter complete address details')),
                        );
                        return;
                      }

                      final newAddr = AddressModel(
                        id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                        tag: selectedTag,
                        name: nameController.text.trim(),
                        addressLine: flatController.text.trim(),
                        area: areaController.text.trim(),
                        city: 'Pune',
                        pincode: pincodeController.text.trim(),
                        mobile: mobileController.text.trim(),
                        icon: selectedTag == 'Office' ? Icons.business_rounded : Icons.home_rounded,
                      );

                      setState(() {
                        _addresses.add(newAddr);
                        _selectedAddressIndex = _addresses.length - 1;
                      });

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('New delivery address saved!'),
                          backgroundColor: Color(0xFF136B3B),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF136B3B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Save Address',
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onConfirmAddress() {
    final selected = _addresses[_selectedAddressIndex];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          totalAmount: widget.totalAmount,
          address: selected,
          slot: _selectedSlot,
          onPaymentSuccess: widget.onOrderCompleted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5), // Light warm natural background
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Delivery Address',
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
                // Address cards list matching the exact screenshot layout
                ...List.generate(_addresses.length, (index) {
                  final addr = _addresses[index];
                  final isSelected = _selectedAddressIndex == index;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedAddressIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFEDE9DF),
                          width: isSelected ? 1.6 : 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? const Color(0xFF136B3B).withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Address Tag Icon
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              addr.icon,
                              size: 24,
                              color: isSelected ? const Color(0xFF136B3B) : const Color(0xFF6B4226),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Address Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  addr.tag,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1F2421),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  addr.name,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textMedium,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  addr.formattedAddress,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    height: 1.4,
                                    color: AppColors.textMedium,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Mobile: ${addr.mobile}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 10),

                          // Radio selection indicator
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFBDBDBD),
                                  width: isSelected ? 6.5 : 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                // Add New Address Button
                InkWell(
                  onTap: _showAddNewAddressSheet,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_rounded, color: Color(0xFF136B3B), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Add New Address',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF136B3B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Delivery Date & Time Slot Card (Compact & Tap to Change)
                InkWell(
                  onTap: _openSelectSlotScreen,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.schedule_rounded,
                            color: Color(0xFF136B3B),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Delivery Slot',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF136B3B),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _selectedSlot.dateLabel,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF136B3B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_selectedSlot.fullDate} • ${_selectedSlot.timeSlot}',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1F2421),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Change',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF136B3B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Sticky Button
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
                  onPressed: _onConfirmAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF136B3B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Deliver to this Address',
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
