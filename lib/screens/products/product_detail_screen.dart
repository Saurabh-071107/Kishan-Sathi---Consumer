import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/auth_manager.dart';
import '../../core/state/cart_manager.dart';
import '../../core/services/api_service.dart';
import '../categories/category_product_list_screen.dart';
import '../farmers/farmer_profile_screen.dart';
import '../navigation/main_navigation_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductItem product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedPackIndex = 0;
  bool _isFavorite = false;
  bool _isNotified = false;
  final CartManager _cartManager = CartManager.instance;

  late final List<Map<String, dynamic>> _packSizes;

  @override
  void initState() {
    super.initState();
    _initPackSizes();
  }

  void _handleNotifyMe() async {
    setState(() => _isNotified = true);
    try {
      await ApiService().requestStockNotification(
        darkstoreId: widget.product.darkstoreId ?? AuthManager.instance.darkstoreId,
        productName: widget.product.name,
        itemId: widget.product.id,
        consumerPhone: AuthManager.instance.userPhone,
        consumerName: AuthManager.instance.userName,
      );
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🔔 Alert Set! We will notify you when ${widget.product.name} is restocked at ${widget.product.darkstoreName ?? AuthManager.instance.darkstoreName}.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: const Color(0xFF136B3B),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _initPackSizes() {
    final unit = widget.product.unit.toLowerCase();
    final basePrice = widget.product.price;

    if (unit.contains('kg')) {
      _packSizes = [
        {'label': '1 kg', 'multiplier': 1.0, 'price': basePrice},
        {'label': '2 kg', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95}, // 5% bulk off
        {'label': '5 kg', 'multiplier': 5.0, 'price': basePrice * 5 * 0.90}, // 10% bulk off
      ];
    } else if (unit.contains('bunch') || unit.contains('piece')) {
      _packSizes = [
        {'label': '1 ${widget.product.unit}', 'multiplier': 1.0, 'price': basePrice},
        {'label': '2 ${widget.product.unit}s', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95},
        {'label': '4 ${widget.product.unit}s', 'multiplier': 4.0, 'price': basePrice * 4 * 0.90},
      ];
    } else if (unit.contains('dozen')) {
      _packSizes = [
        {'label': '1 Dozen (12 pcs)', 'multiplier': 1.0, 'price': basePrice},
        {'label': '2 Dozen (24 pcs)', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95},
      ];
    } else if (unit.contains('500ml') || unit.contains('250ml') || unit.contains('l')) {
      _packSizes = [
        {'label': widget.product.unit, 'multiplier': 1.0, 'price': basePrice},
        {'label': '1 Litre', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95},
        {'label': '2 Litres', 'multiplier': 4.0, 'price': basePrice * 4 * 0.90},
      ];
    } else if (unit.contains('250g') || unit.contains('200g')) {
      _packSizes = [
        {'label': widget.product.unit, 'multiplier': 1.0, 'price': basePrice},
        {'label': '500g Pack', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95},
        {'label': '1 kg Family Pack', 'multiplier': 4.0, 'price': basePrice * 4 * 0.90},
      ];
    } else {
      _packSizes = [
        {'label': 'Standard (${widget.product.unit})', 'multiplier': 1.0, 'price': basePrice},
        {'label': 'Family Pack', 'multiplier': 2.0, 'price': basePrice * 2 * 0.95},
      ];
    }
  }

  double get _currentPrice => _packSizes[_selectedPackIndex]['price'] as double;
  String get _currentPackLabel => _packSizes[_selectedPackIndex]['label'] as String;

  void _onAddToCart() {
    final p = widget.product;
    _cartManager.addItem(
      id: p.id,
      name: p.name,
      packSize: _currentPackLabel,
      unitPrice: _currentPrice,
      imagePath: p.imagePath,
      weightPerUnit: p.unit,
      harvestSource: p.harvestSource,
      quantity: 1,
    );
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $_currentPackLabel ${widget.product.name} to basket!'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5), // Light warm natural background
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Top App Bar with Image & Overlay Icons
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: const Color(0xFFFAF8F5),
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  ListenableBuilder(
                    listenable: _cartManager,
                    builder: (context, _) {
                      return Container(
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.shopping_cart_outlined,
                                color: AppColors.textDark,
                                size: 20,
                              ),
                              onPressed: () {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const MainNavigationScreen(initialIndex: 2),
                                  ),
                                  (route) => false,
                                );
                              },
                            ),
                            if (_cartManager.totalCount > 0)
                              Positioned(
                                right: 2,
                                top: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE67A28),
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${_cartManager.totalCount}',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.share_outlined, color: AppColors.textDark, size: 20),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sharing product link...')),
                        );
                      },
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: _isFavorite ? Colors.red : AppColors.textDark,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _isFavorite = !_isFavorite;
                        });
                      },
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        p.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFEAF5EE),
                          child: const Center(
                            child: Icon(Icons.eco_rounded, color: AppColors.primary, size: 72),
                          ),
                        ),
                      ),
                      // Soft gradient scrim
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.3),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.05),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Product Info Sheet Section (Minimal white space, high density)
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Title & Chemical-Free Tag
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1B241E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Fresh & Juicy Farm Harvest',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFC8E6C9)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF1B5E20)),
                                const SizedBox(width: 4),
                                Text(
                                  'Chemical Free',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1B5E20),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 2. Price & Rating Row
                      Row(
                        children: [
                          Text(
                            '₹${_currentPrice.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF136B3B),
                            ),
                          ),
                          Text(
                            ' / $_currentPackLabel',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFFFECB3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFA000)),
                                const SizedBox(width: 4),
                                Text(
                                  '4.8',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF5D4037),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(256)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (!widget.product.isAvailable || widget.product.status == 'Out of Stock') ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFB74D)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, color: Color(0xFFE65100), size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Currently Out of Stock',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFE65100),
                                      ),
                                    ),
                                    Text(
                                      'Unavailable at ${widget.product.darkstoreName ?? AuthManager.instance.darkstoreName}. Tap Notify Me below to get notified when fresh harvest arrives!',
                                      style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF5D4037)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFFEDE9DF), height: 1, thickness: 1),
                      const SizedBox(height: 14),

                      // 3. Product Description
                      Text(
                        'Product Description',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1B241E),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Harvested freshly at peak ripeness from certified local farms. Grown naturally using organic compost and pure well water without harmful pesticides, chemical sprays, or artificial ripening agents.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.textMedium,
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFFEDE9DF), height: 1, thickness: 1),
                      const SizedBox(height: 14),

                      // 4. Grown by Farmer Card
                      Text(
                        'Grown by Farmer',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1B241E),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FarmerProfileScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8F5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE8E5DC), width: 1),
                          ),
                          child: Row(
                            children: [
                              // Farmer Avatar
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF5EE),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFC8E6C9), width: 1.5),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/farmer_portrait.jpg',
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Farmer Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Ramlal Yadav',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF1F2421),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(Icons.check_circle_rounded, color: Color(0xFF136B3B), size: 16),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Village: Khed, Pune, Maharashtra',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: AppColors.textMedium,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, color: Color(0xFFFFA000), size: 14),
                                        const SizedBox(width: 3),
                                        Text(
                                          '4.8 Farmer Rating',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF136B3B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Color(0xFF136B3B), size: 22),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFFEDE9DF), height: 1, thickness: 1),
                      const SizedBox(height: 14),

                      // 5. Available Pack Sizes
                      Text(
                        'Available Quantity',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1B241E),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(_packSizes.length, (index) {
                          final pack = _packSizes[index];
                          final isSelected = _selectedPackIndex == index;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedPackIndex = index;
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFEAF5EE) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFD6D2C8),
                                  width: isSelected ? 1.6 : 1.0,
                                ),
                              ),
                              child: Text(
                                pack['label'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? const Color(0xFF136B3B) : const Color(0xFF2C3E50),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom Sticky Add to Cart / Stepper Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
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
                    // Price display
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${_currentPrice.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF136B3B),
                          ),
                        ),
                        Text(
                          _currentPackLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 24),

                    // Add to Cart Button or Stepper OR Notify Me
                    if (!widget.product.isAvailable || widget.product.status == 'Out of Stock')
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _handleNotifyMe,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isNotified ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isNotified ? Icons.check_circle_rounded : Icons.notifications_active_outlined,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isNotified ? 'Alert Activated ✓' : 'Notify Me When Available',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListenableBuilder(
                          listenable: _cartManager,
                          builder: (context, _) {
                            final cartQty = _cartManager.getItemQuantity(widget.product.id);

                            if (cartQty == 0) {
                              return ElevatedButton(
                                onPressed: _onAddToCart,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.shopping_cart_outlined, size: 18, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Add to Cart',
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                          return Row(
                            children: [
                              Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF5EE),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFC8E6C9)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, color: AppColors.primary, size: 18),
                                      onPressed: () {
                                        _cartManager.decrementItem(widget.product.id);
                                      },
                                    ),
                                    Text(
                                      '$cartQty',
                                      style: GoogleFonts.poppins(
                                        color: AppColors.primary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add, color: AppColors.primary, size: 18),
                                      onPressed: () {
                                        final p = widget.product;
                                        _cartManager.addItem(
                                          id: p.id,
                                          name: p.name,
                                          packSize: _currentPackLabel,
                                          unitPrice: _currentPrice,
                                          imagePath: p.imagePath,
                                          weightPerUnit: p.unit,
                                          harvestSource: p.harvestSource,
                                          quantity: 1,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const MainNavigationScreen(initialIndex: 2),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'View Cart',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
