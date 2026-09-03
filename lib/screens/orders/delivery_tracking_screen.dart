import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/state/auth_manager.dart';
import '../navigation/main_navigation_screen.dart';

class DeliveryTrackingScreen extends StatefulWidget {
  final String? orderId;
  final String? orderDate;
  final String? expectedSlot;
  final int? totalItems;
  final double? totalAmount;
  final String? deliveryAddress;
  final List<dynamic>? items;

  const DeliveryTrackingScreen({
    super.key,
    this.orderId,
    this.orderDate,
    this.expectedSlot,
    this.totalItems,
    this.totalAmount,
    this.deliveryAddress,
    this.items,
  });

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  bool _isLoading = false;
  Map<String, dynamic>? _loadedOrder;

  late String _orderId;
  late String _orderDate;
  late String _expectedSlot;
  late int _totalItems;
  late double _totalAmount;
  late String _deliveryAddress;
  late List<dynamic> _items;
  late String _orderStatus;
  late String _darkstoreName;

  @override
  void initState() {
    super.initState();
    _initOrderState();
  }

  void _initOrderState() {
    if (widget.orderId != null &&
        widget.orderId!.isNotEmpty &&
        widget.orderId != '#CORD-LIVE') {
      _orderId = widget.orderId!;
      _orderDate = widget.orderDate ?? 'Today';
      _expectedSlot = widget.expectedSlot ?? 'Express Delivery (5-10 Mins)';
      _totalAmount = widget.totalAmount ?? 0.0;
      _items = widget.items ?? [];
      _totalItems = widget.totalItems ?? (_items.isNotEmpty ? _items.length : 1);
      _deliveryAddress = widget.deliveryAddress ?? AuthManager.instance.userAddress;
      _orderStatus = 'pending';
      _darkstoreName = AuthManager.instance.darkstoreName;
    } else {
      _orderId = '';
      _orderDate = 'Today';
      _expectedSlot = 'Express Delivery (5-10 Mins)';
      _totalItems = 0;
      _totalAmount = 0.0;
      _deliveryAddress = AuthManager.instance.userAddress;
      _items = [];
      _orderStatus = 'pending';
      _darkstoreName = AuthManager.instance.darkstoreName;
      _fetchLatestOrder();
    }
  }

  Future<void> _fetchLatestOrder() async {
    setState(() => _isLoading = true);
    try {
      final orders = await ApiService().get('/consumers/orders') as List<dynamic>?;
      if (orders != null && orders.isNotEmpty) {
        final latest = orders.first as Map<String, dynamic>;
        final itemsList = (latest['items'] as List<dynamic>?) ?? [];

        String formattedDate = 'Recent';
        if (latest['created_at'] != null) {
          final raw = latest['created_at'];
          final ms = raw is int && raw < 1e11 ? raw * 1000 : (int.tryParse(raw.toString()) ?? 0);
          if (ms > 0) {
            final dt = DateTime.fromMillisecondsSinceEpoch(ms);
            formattedDate = '${dt.day} ${_getMonthName(dt.month)} ${dt.year}';
          }
        }

        if (mounted) {
          setState(() {
            _loadedOrder = latest;
            _orderId = latest['id']?.toString() ?? 'CORD-001';
            _orderDate = formattedDate;
            _orderStatus = (latest['status']?.toString() ?? 'pending').toLowerCase();
            _totalAmount = (latest['total_amount'] as num?)?.toDouble() ?? 0.0;
            _items = itemsList;
            _totalItems = itemsList.isNotEmpty ? itemsList.length : 1;
            _deliveryAddress = latest['notes']?.toString() ?? AuthManager.instance.userAddress;
            _darkstoreName = latest['to_name']?.toString() ??
                latest['darkstore_name']?.toString() ??
                AuthManager.instance.darkstoreName;
            _expectedSlot = 'Express Delivery (5-10 Mins)';
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _loadedOrder = null;
            _isLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }

  void _navigateToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const MainNavigationScreen(initialIndex: 0),
      ),
      (route) => false,
    );
  }

  int _calculateStepIndex() {
    switch (_orderStatus) {
      case 'in_progress':
      case 'processing':
        return 2;
      case 'dispatched':
        return 3;
      case 'completed':
      case 'delivered':
        return 4;
      case 'pending':
      default:
        return 1;
    }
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
              '$_orderId • $_orderDate',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            const Divider(color: Color(0xFFEDE9DF), height: 1),
            const SizedBox(height: 12),

            if (_items.isNotEmpty)
              ..._items.map((item) {
                final name = item['name']?.toString() ?? 'Produce Item';
                final qty = item['pack_size']?.toString() ?? '${item['qty'] ?? 1} ${item['unit'] ?? 'kg'}';
                final price = '₹${item['price'] ?? item['unit_price'] ?? 0}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildItemDetailRow(name, qty, price),
                );
              })
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildItemDetailRow('Produce Order ($_totalItems Items)', '$_totalItems Items', '₹${_totalAmount.toStringAsFixed(0)}'),
              ),

            const SizedBox(height: 14),
            const Divider(color: Color(0xFFEDE9DF), height: 1),
            const SizedBox(height: 12),

            Text(
              'Fulfillment Hub:',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              _darkstoreName,
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              'Delivery Address:',
              style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              _deliveryAddress,
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),
            Text(
              'Payment Mode: Paid via UPI (₹${_totalAmount.toStringAsFixed(0)})',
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
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFAF8F5),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'My Order',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_orderId.isEmpty && _loadedOrder == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFAF8F5),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'My Orders',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF5EE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shopping_basket_outlined, color: AppColors.primary, size: 48),
                ),
                const SizedBox(height: 20),
                Text(
                  'No Orders Placed Yet',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You haven\'t placed any orders yet. Explore our farm fresh produce catalog for express 5-10 minute delivery!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textMedium,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 220,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _navigateToHome,
                    icon: const Icon(Icons.eco_rounded, size: 18),
                    label: Text(
                      'Browse Produce',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentStep = _calculateStepIndex();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _navigateToHome();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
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
                        Text(
                          'Order $_orderId',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1F2421),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Placed on $_orderDate',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 14),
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
                                    currentStep >= 3
                                        ? 'Out for Delivery'
                                        : (currentStep == 2 ? 'Packing at Hub' : 'Order Confirmed'),
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF136B3B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Connected to $_darkstoreName',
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
                        _buildStepper(currentStep),
                        const SizedBox(height: 22),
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
                                      _expectedSlot,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _deliveryAddress,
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
                              '$_totalItems items',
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
                              '₹${_totalAmount.toStringAsFixed(0)}',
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
                          child: Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _darkstoreName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF136B3B),
                                ),
                              ),
                              Text(
                                currentStep >= 3
                                    ? 'Local Express Rider • Out for Delivery'
                                    : 'Live Hub Packing & Quality Check',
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
                              SnackBar(
                                content: Text('Connected to $_darkstoreName Support Desk'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                          icon: const Icon(Icons.support_agent_rounded, color: Color(0xFF136B3B), size: 24),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
                      child: OutlinedButton(
                        onPressed: _navigateToHome,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF136B3B), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Back to Home',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF136B3B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _showOrderDetailsSheet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF136B3B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                        ),
                        child: Text(
                          'Order Details',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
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
      ),
    );
  }

  Widget _buildStepper(int currentStep) {
    return Column(
      children: [
        Row(
          children: [
            _buildStepIcon(1, Icons.check, currentStep >= 1),
            _buildStepLine(currentStep >= 2),
            _buildStepIcon(2, Icons.inventory_2_outlined, currentStep >= 2),
            _buildStepLine(currentStep >= 3),
            _buildStepIcon(3, Icons.delivery_dining_outlined, currentStep >= 3),
            _buildStepLine(currentStep >= 4),
            _buildStepIcon(4, Icons.check_circle_outline_rounded, currentStep >= 4),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStepLabel('Confirmed', currentStep >= 1),
            _buildStepLabel('Processing', currentStep >= 2),
            _buildStepLabel('Out for\nDelivery', currentStep >= 3, align: TextAlign.center),
            _buildStepLabel('Delivered', currentStep >= 4, align: TextAlign.right),
          ],
        ),
      ],
    );
  }

  Widget _buildStepIcon(int step, IconData icon, bool isCompleted) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF136B3B) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCompleted ? const Color(0xFF136B3B) : const Color(0xFFCFD5D0),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 16,
          color: isCompleted ? Colors.white : const Color(0xFF8C9B90),
        ),
      ),
    );
  }

  Widget _buildStepLine(bool isCompleted) {
    return Expanded(
      child: Container(
        height: 2,
        color: isCompleted ? const Color(0xFF136B3B) : const Color(0xFFE2E7E3),
      ),
    );
  }

  Widget _buildStepLabel(String label, bool isCompleted, {TextAlign align = TextAlign.left}) {
    return SizedBox(
      width: 64,
      child: Text(
        label,
        textAlign: align,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: isCompleted ? FontWeight.w700 : FontWeight.w500,
          color: isCompleted ? const Color(0xFF136B3B) : const Color(0xFF8C9B90),
          height: 1.2,
        ),
      ),
    );
  }
}
