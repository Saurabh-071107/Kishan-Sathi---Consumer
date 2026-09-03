import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/auth_manager.dart';
import '../../core/state/cart_manager.dart';
import '../products/product_detail_screen.dart';
import '../navigation/main_navigation_screen.dart';
import '../../core/services/api_service.dart';

class ProductItem {
  final String id;
  final String name;
  final String subCategory;
  final double price;
  final String unit;
  final String harvestSource;
  final String imagePath;
  final double rating;
  final bool isAvailable;
  final double availableQty;
  final String status;
  final String? darkstoreId;
  final String? darkstoreName;

  const ProductItem({
    required this.id,
    required this.name,
    required this.subCategory,
    required this.price,
    required this.unit,
    this.harvestSource = 'Fresh from Farm',
    required this.imagePath,
    this.rating = 4.8,
    this.isAvailable = true,
    this.availableQty = 100.0,
    this.status = 'In Stock',
    this.darkstoreId,
    this.darkstoreName,
  });
}

class CategoryProductListScreen extends StatefulWidget {
  final String categoryId;
  final String categoryTitle;

  const CategoryProductListScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  @override
  State<CategoryProductListScreen> createState() => _CategoryProductListScreenState();
}

class _CategoryProductListScreenState extends State<CategoryProductListScreen> {
  String _selectedSubCategory = 'All';
  String _searchQuery = '';
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final CartManager _cartManager = CartManager.instance;
  final Set<String> _notifiedProductIds = {};

  late final Map<String, List<String>> _categorySubCategories;
  late Map<String, List<ProductItem>> _categoryProducts;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initCatalogData();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final activeDarkstoreId = AuthManager.instance.darkstoreId;
      final products = await ApiService().getProduce(
        darkstoreId: activeDarkstoreId,
        category: widget.categoryTitle,
      );
      setState(() {
        _categoryProducts = {
          widget.categoryId: products.map((p) {
            final isOutOfStock = p['is_available'] == false ||
                p['status'] == 'Out of Stock' ||
                ((p['available_qty'] as num?)?.toDouble() ?? 10) <= 0;

            final price = (p['price_per_unit'] as num?)?.toDouble() ??
                (p['price_per_kg'] as num?)?.toDouble() ??
                24.0;

            final prodName = p['product_name']?.toString() ?? 'Produce';
            return ProductItem(
              id: p['id']?.toString() ?? '1',
              name: prodName,
              subCategory: 'Fresh',
              price: price,
              unit: p['unit']?.toString() ?? 'kg',
              harvestSource: p['farmer_name']?.toString() ?? 'Local Fresh Hub',
              imagePath: _getImageForProduct(prodName, widget.categoryId),
              isAvailable: !isOutOfStock,
              availableQty: (p['available_qty'] as num?)?.toDouble() ?? 0.0,
              status: p['status']?.toString() ?? (isOutOfStock ? 'Out of Stock' : 'In Stock'),
              darkstoreId: p['darkstore_id']?.toString() ?? activeDarkstoreId,
              darkstoreName: p['darkstore_name']?.toString() ?? AuthManager.instance.darkstoreName,
            );
          }).toList()
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _categoryProducts = {widget.categoryId: []};
        _isLoading = false;
      });
    }
  }

  String _getImageForProduct(String name, String categoryId) {
    final lower = name.toLowerCase();
    if (lower.contains('tomato')) return 'assets/images/products/tomato.jpg';
    if (lower.contains('potato') || lower.contains('aloo')) return 'assets/images/products/potato.jpg';
    if (lower.contains('onion') || lower.contains('pyaz')) return 'assets/images/products/onion.jpg';
    if (lower.contains('banana') || lower.contains('kela')) return 'assets/images/products/banana.jpg';
    if (lower.contains('apple') || lower.contains('seb')) return 'assets/images/products/apple.jpg';
    if (lower.contains('papaya')) return 'assets/images/products/papaya.jpg';
    if (lower.contains('wheat') || lower.contains('atta') || lower.contains('gehu')) return 'assets/images/products/wheat.jpg';
    if (lower.contains('rice') || lower.contains('chawal') || lower.contains('basmati')) return 'assets/images/products/rice.jpg';
    if (lower.contains('dal') || lower.contains('pulse') || lower.contains('chana') || lower.contains('toor')) return 'assets/images/products/moong_dal.jpg';
    if (lower.contains('milk') || lower.contains('ghee') || lower.contains('paneer')) return 'assets/images/products/milk.jpg';
    if (lower.contains('oil') || lower.contains('mustard') || lower.contains('sarson')) return 'assets/images/products/oil.jpg';
    
    if (categoryId == 'vegetables') return 'assets/images/products/tomato.jpg';
    if (categoryId == 'fruits') return 'assets/images/products/papaya.jpg';
    if (categoryId == 'grains') return 'assets/images/products/wheat.jpg';
    if (categoryId == 'pulses') return 'assets/images/products/moong_dal.jpg';
    return 'assets/images/products/tomato.jpg';
  }

  void _handleNotifyMe(ProductItem item) async {
    setState(() {
      _notifiedProductIds.add(item.id);
    });
    try {
      await ApiService().requestStockNotification(
        darkstoreId: item.darkstoreId ?? AuthManager.instance.darkstoreId,
        productName: item.name,
        itemId: item.id,
        consumerPhone: AuthManager.instance.userPhone,
        consumerName: AuthManager.instance.userName,
      );
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🔔 Notification set for ${item.name}! We will alert you when stock arrives at ${item.darkstoreName ?? AuthManager.instance.darkstoreName}.'),
        backgroundColor: const Color(0xFF136B3B),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initCatalogData() {
    _categorySubCategories = {
      'vegetables': ['All', 'Fruiting', 'Root Veggies', 'Leafy Greens', 'Gourd & Squash', 'Herbs'],
      'fruits': ['All', 'Seasonal', 'Citrus', 'Tropical', 'Melons', 'Berries'],
      'grains': ['All', 'Wheat & Atta', 'Rice', 'Basmati', 'Flours'],
      'pulses': ['All', 'Moong Dal', 'Toor Dal', 'Chana Dal', 'Urad Dal', 'Rajma'],
      'spices': ['All', 'Whole Spices', 'Ground Powders', 'Turmeric & Chilli', 'Herbs'],
      'oils': ['All', 'Mustard Oil', 'Groundnut Oil', 'Sesame Oil', 'Coconut Oil'],
      'millets': ['All', 'Ragi (Finger)', 'Jowar (Sorghum)', 'Bajra (Pearl)', 'Foxtail'],
      'dry_fruits': ['All', 'Almonds (Badam)', 'Cashews (Kaju)', 'Walnuts', 'Raisins'],
      'organic': ['All', 'Organic Greens', 'Farm Veggies', 'Microgreens', 'Herbs'],
      'flowers': ['All', 'Fresh Blooms', 'Puja Flowers', 'Nursery Plants', 'Seeds'],
      'dairy': ['All', 'Desi Cow Milk (A2)', 'Buffalo Milk', 'Pure Ghee', 'Fresh Paneer'],
    };

    _categoryProducts = {
      widget.categoryId: [],
    };
  }

  void _incrementProduct(ProductItem item) {
    _cartManager.addItem(
      id: item.id,
      name: item.name,
      packSize: item.unit,
      unitPrice: item.price,
      imagePath: item.imagePath,
      weightPerUnit: item.unit,
      harvestSource: item.harvestSource,
      category: widget.categoryTitle,
      quantity: 1,
    );
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${item.name} to basket!'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _decrementProduct(String id) {
    _cartManager.decrementItem(id);
  }

  void _showSortFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort & Filter Products',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded, color: AppColors.primary),
              title: Text('Popularity / Best Selling', style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.arrow_upward_rounded, color: AppColors.primary),
              title: Text('Price: Low to High', style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward_rounded, color: AppColors.primary),
              title: Text('Price: High to Low', style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.near_me_outlined, color: AppColors.primary),
              title: Text('Nearest Farm Distance', style: GoogleFonts.poppins(fontSize: 14)),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get product items for category (fallback to vegetables if not found)
    final allCategoryItems = _categoryProducts[widget.categoryId] ??
        _categoryProducts['vegetables'] ??
        const [];

    final subCategories = _categorySubCategories[widget.categoryId] ??
        ['All', 'Fresh', 'Special'];

    // Filter items
    final filteredItems = allCategoryItems.where((item) {
      final matchesSub = _selectedSubCategory == 'All' || item.subCategory == _selectedSubCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.harvestSource.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSub && matchesSearch;
    }).toList();

    return ListenableBuilder(
      listenable: _cartManager,
      builder: (context, _) {
        final totalCartCount = _cartManager.totalCount;
        final totalCartPrice = _cartManager.itemsSubtotal;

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
            title: _isSearchOpen
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: GoogleFonts.poppins(fontSize: 15, color: AppColors.textDark),
                    decoration: const InputDecoration(
                      hintText: 'Search fresh veggies, fruits...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: AppColors.textMuted),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  )
                : Row(
                    children: [
                      Text(
                        widget.categoryTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1B241E),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${filteredItems.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
            actions: [
              IconButton(
                icon: Icon(
                  _isSearchOpen ? Icons.close_rounded : Icons.search_rounded,
                  color: AppColors.textDark,
                ),
                onPressed: () {
                  setState(() {
                    _isSearchOpen = !_isSearchOpen;
                    if (!_isSearchOpen) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: AppColors.textDark),
                onPressed: _showSortFilterModal,
              ),
              IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_cart_outlined, color: AppColors.textDark, size: 24),
                    if (totalCartCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE67A28),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Center(
                            child: Text(
                              '$totalCartCount',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainNavigationScreen(initialIndex: 2),
                    ),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Subcategory Horizontal Scroll Tabs
              Container(
                height: 48,
                color: const Color(0xFFFAF8F5),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  itemCount: subCategories.length,
                  itemBuilder: (context, index) {
                    final sub = subCategories[index];
                    final isSelected = _selectedSubCategory == sub;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedSubCategory = sub;
                          });
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF136B3B) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF136B3B) : const Color(0xFFEDE9DF),
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              sub,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textMedium,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const Divider(color: Color(0xFFEDE9DF), height: 1, thickness: 1),

              // Product Listing
              Expanded(
                child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : filteredItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              'No products found in this category',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        itemCount: filteredItems.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: Color(0xFFEDE9DF),
                          height: 1,
                          thickness: 1,
                        ),
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          final qty = _cartManager.getItemQuantity(item.id);

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Product Image & Info wrapped in InkWell for detail view
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ProductDetailScreen(product: item),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Row(
                                      children: [
                                        // Real Product Image (Square with soft border & organic bg)
                                        Stack(
                                          children: [
                                            Container(
                                              width: 78,
                                              height: 78,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF9FBF7),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(color: const Color(0xFFE8EDE4), width: 1.2),
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(10),
                                                child: Image.asset(
                                                  item.imagePath,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => const Center(
                                                    child: Icon(Icons.eco_rounded, color: AppColors.primary, size: 36),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (!item.isAvailable || item.status == 'Out of Stock')
                                              Positioned(
                                                top: 4,
                                                left: 4,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFD32F2F),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    'Out of Stock',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(width: 14),

                                        // Product Info (Name, Price, Fresh tag)
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                item.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFF1F2421),
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              RichText(
                                                text: TextSpan(
                                                  style: GoogleFonts.poppins(
                                                    color: const Color(0xFF1F2421),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                  children: [
                                                    TextSpan(text: '₹${item.price.toStringAsFixed(0)}'),
                                                    TextSpan(
                                                      text: ' / ${item.unit}',
                                                      style: GoogleFonts.poppins(
                                                        color: AppColors.textMuted,
                                                        fontSize: 11.5,
                                                        fontWeight: FontWeight.w400,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                item.isAvailable ? item.harvestSource : 'Out of stock in ${item.darkstoreName ?? "hub"}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: item.isAvailable ? const Color(0xFF136B3B) : const Color(0xFFD32F2F),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // Add / Stepper Button OR Notify Me Button
                                if (!item.isAvailable || item.status == 'Out of Stock')
                                  InkWell(
                                    onTap: () => _handleNotifyMe(item),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _notifiedProductIds.contains(item.id)
                                            ? const Color(0xFFE8F5E9)
                                            : const Color(0xFFFFF3E0),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: _notifiedProductIds.contains(item.id)
                                              ? const Color(0xFF81C784)
                                              : const Color(0xFFFFB74D),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _notifiedProductIds.contains(item.id)
                                                ? Icons.check_circle_rounded
                                                : Icons.notifications_active_outlined,
                                            size: 15,
                                            color: _notifiedProductIds.contains(item.id)
                                                ? const Color(0xFF2E7D32)
                                                : const Color(0xFFE65100),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _notifiedProductIds.contains(item.id) ? 'Notified' : 'Notify Me',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: _notifiedProductIds.contains(item.id)
                                                  ? const Color(0xFF2E7D32)
                                                  : const Color(0xFFE65100),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else if (qty == 0)
                                  InkWell(
                                    onTap: () => _incrementProduct(item),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF136B3B),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF136B3B).withValues(alpha: 0.25),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.add_rounded, color: Colors.white, size: 22),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF136B3B),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          onTap: () => _decrementProduct(item.id),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 4),
                                            child: Icon(Icons.remove, color: Colors.white, size: 16),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          child: Text(
                                            '$qty',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _incrementProduct(item),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 4),
                                            child: Icon(Icons.add, color: Colors.white, size: 16),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              // Bottom Floating Cart Bar
              if (totalCartCount > 0)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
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
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF136B3B),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$totalCartCount ${totalCartCount == 1 ? 'item' : 'items'} | ₹${totalCartPrice.toStringAsFixed(0)}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '⚡ Deliver in 5 min',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFFDCEDC8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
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
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF136B3B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'View Cart',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF136B3B),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF136B3B)),
                              ],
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
      },
    );
  }
}
