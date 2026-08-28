import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/cart_manager.dart';
import '../address/select_address_screen.dart';
import '../categories/categories_screen.dart';

class CartScreen extends StatefulWidget {
  final bool isFromBottomNav;
  final VoidCallback? onNavigateToExplore;

  const CartScreen({
    super.key,
    this.isFromBottomNav = false,
    this.onNavigateToExplore,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartManager _cartManager = CartManager.instance;
  String _deliveryAddress = '101, Green Vihar Society, Viman Nagar, Pune - 411014';

  Future<void> _openSelectAddressScreen() async {
    if (_cartManager.items.isEmpty) return;

    final selected = await Navigator.push<AddressModel>(
      context,
      MaterialPageRoute(
        builder: (context) => SelectAddressScreen(
          totalAmount: _cartManager.grandTotal,
          onOrderCompleted: () {
            _cartManager.clearCart();
          },
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _deliveryAddress =
            '${selected.addressLine}, ${selected.area}, ${selected.city} - ${selected.pincode}';
      });
    }
  }

  void _incrementQty(String id) {
    _cartManager.incrementItem(id);
  }

  void _decrementQty(String id) {
    _cartManager.decrementItem(id);
  }

  void _removeItem(String id, String name, int index) {
    final removed = _cartManager.removeItem(id);
    if (removed != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed $name from basket'),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: Colors.amber,
            onPressed: () {
              _cartManager.insertItem(index, removed);
            },
          ),
          backgroundColor: const Color(0xFF2C3E50),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _clearCart() {
    if (_cartManager.items.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Clear Cart?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          'Are you sure you want to remove all items from your basket?',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMedium),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.textMedium),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _cartManager.clearCart();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _cartManager,
      builder: (context, _) {
        final items = _cartManager.items;
        final isCartEmpty = items.isEmpty;

        return Scaffold(
          backgroundColor: const Color(0xFFFAF8F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFAF8F5),
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: !widget.isFromBottomNav,
            leading: widget.isFromBottomNav
                ? null
                : IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textDark,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
            title: Row(
              children: [
                Text(
                  'My Cart',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1B241E),
                  ),
                ),
                if (!isCartEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    '(${items.length})',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              if (!isCartEmpty)
                TextButton(
                  onPressed: _clearCart,
                  child: Text(
                    'Clear Cart',
                    style: GoogleFonts.poppins(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: isCartEmpty
              ? _buildEmptyCart()
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    // Delivery Address Quick Info Bar
                    InkWell(
                      onTap: _openSelectAddressScreen,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF5EE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFC8E6C9),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '⚡ Delivering in 5 min to Home',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    _deliveryAddress,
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
                            const SizedBox(width: 6),
                            Text(
                              'Change',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Cart Items List
                    ...List.generate(items.length, (index) {
                      final item = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFEDE9DF),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.025),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Product Thumbnail
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF8F5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE8EDE4),
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.all(3),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: Image.asset(
                                  item.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.eco_rounded,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1F2421),
                                    ),
                                  ),
                                  Text(
                                    item.packSize,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Quantity Stepper
                                  Container(
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFAF8F5),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFD6D2C8),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          onTap: () => _decrementQty(item.id),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            child: Icon(
                                              Icons.remove,
                                              size: 15,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            '${item.quantity}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1F2421),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _incrementQty(item.id),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            child: Icon(
                                              Icons.add,
                                              size: 15,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Price & Delete
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${item.totalPrice.toStringAsFixed(0)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1F2421),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () => _removeItem(
                                    item.id,
                                    item.name,
                                    index,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: Color(0xFF9E9E9E),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 10),

                    // Bill Breakdown
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFEDE9DF),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bill Details',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F2421),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildBillRow(
                            'Total Items',
                            '${_cartManager.totalCount} items',
                          ),
                          const SizedBox(height: 8),
                          _buildBillRow(
                            'Items Subtotal',
                            '₹${_cartManager.itemsSubtotal.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: 8),
                          _buildBillRow(
                            'Delivery Fee (5 min Express)',
                            '₹${_cartManager.deliveryFee.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: 8),
                          _buildBillRow(
                            'Farmer Support & Packaging',
                            '₹${_cartManager.handlingFee.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: 12),
                          const Divider(
                            color: Color(0xFFEDE9DF),
                            height: 1,
                            thickness: 1,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Grand Total',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1F2421),
                                ),
                              ),
                              Text(
                                '₹${_cartManager.grandTotal.toStringAsFixed(0)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Prominent Proceed to Checkout Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _openSelectAddressScreen,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '₹${_cartManager.grandTotal.toStringAsFixed(0)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${_cartManager.totalCount} ${_cartManager.totalCount == 1 ? 'item' : 'items'} • Grand Total',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFDCEDC8),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  'Proceed to Checkout',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Extra space at bottom so checkout button is comfortably above floating nav bar
                    SizedBox(height: widget.isFromBottomNav ? 130 : 24),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildBillRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF1F2421),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  static const List<Map<String, dynamic>> _recommendedProducts = [
    {
      'id': 'rec_tomato',
      'name': 'Tomato (Desi)',
      'packSize': '1 kg',
      'price': 28.0,
      'imagePath': 'assets/images/products/tomato.jpg',
      'harvestSource': 'Nashik Farm Direct',
      'category': 'Vegetables',
      'tag': 'Fresh Harvest',
    },
    {
      'id': 'rec_potato',
      'name': 'Potato (Desi)',
      'packSize': '1 kg',
      'price': 22.0,
      'imagePath': 'assets/images/products/potato.jpg',
      'harvestSource': 'Manchar Soil Farms',
      'category': 'Vegetables',
      'tag': 'Best Seller',
    },
    {
      'id': 'rec_onion',
      'name': 'Onion (Desi)',
      'packSize': '1 kg',
      'price': 30.0,
      'imagePath': 'assets/images/products/onion.jpg',
      'harvestSource': 'Lasalgaon Mandi Direct',
      'category': 'Vegetables',
      'tag': 'Daily Pick',
    },
    {
      'id': 'rec_apple',
      'name': 'Royal Apple',
      'packSize': '1 kg (4 pcs)',
      'price': 140.0,
      'imagePath': 'assets/images/products/apple.jpg',
      'harvestSource': 'Kinnaur Orchards',
      'category': 'Fruits',
      'tag': 'Sweet & Crisp',
    },
    {
      'id': 'rec_banana',
      'name': 'Robusta Banana',
      'packSize': '1 Dozen',
      'price': 45.0,
      'imagePath': 'assets/images/products/banana.jpg',
      'harvestSource': 'Jalgaon Farms',
      'category': 'Fruits',
      'tag': 'Natural Ripened',
    },
    {
      'id': 'rec_milk',
      'name': 'Pure Cow Milk',
      'packSize': '500 ml',
      'price': 35.0,
      'imagePath': 'assets/images/products/milk.jpg',
      'harvestSource': 'Gir Gaushala Fresh',
      'category': 'Dairy',
      'tag': 'Fresh Daily',
    },
  ];

  Widget _buildEmptyCart() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        widget.isFromBottomNav ? 115 : 30,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Empty Hero Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEFECE6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5EE),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFD4EBDC),
                      width: 1.8,
                    ),
                  ),
                  child: const Icon(
                    Icons.shopping_basket_outlined,
                    size: 38,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your Basket is Empty',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Explore fresh farm picks below or browse all categories.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      if (widget.onNavigateToExplore != null) {
                        widget.onNavigateToExplore!();
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CategoriesScreen(),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.grid_view_rounded, size: 16, color: AppColors.primary),
                    label: Text(
                      'Browse All Categories',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Recommended Items Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: Color(0xFF1B5E20),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended for You',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F2421),
                      ),
                    ),
                    Text(
                      'Fresh direct farm harvests in high demand',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Recommended Items Grid (2 columns)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recommendedProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final item = _recommendedProducts[index];
              final String id = item['id'] as String;
              final String name = item['name'] as String;
              final String packSize = item['packSize'] as String;
              final double price = item['price'] as double;
              final String imagePath = item['imagePath'] as String;
              final String harvestSource = item['harvestSource'] as String;
              final String category = item['category'] as String;
              final String tag = item['tag'] as String;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEFECE6)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image with Tag Pill
                    Stack(
                      children: [
                        Container(
                          height: 105,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF9FBF7),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            child: Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Center(
                                child: Icon(Icons.eco_rounded, color: AppColors.primary, size: 36),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF136B3B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tag,
                              style: GoogleFonts.poppins(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Details & Add Action
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1F2421),
                              ),
                            ),
                            Text(
                              harvestSource,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF136B3B),
                              ),
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '₹${price.toStringAsFixed(0)}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF1F2421),
                                      ),
                                    ),
                                    Text(
                                      packSize,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                InkWell(
                                  onTap: () {
                                    _cartManager.addItem(
                                      id: id,
                                      name: name,
                                      packSize: packSize,
                                      unitPrice: price,
                                      imagePath: imagePath,
                                      weightPerUnit: packSize,
                                      harvestSource: harvestSource,
                                      category: category,
                                      quantity: 1,
                                    );
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added $name to basket!'),
                                        backgroundColor: AppColors.primary,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF136B3B),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.add, size: 14, color: Colors.white),
                                        const SizedBox(width: 2),
                                        Text(
                                          'Add',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
