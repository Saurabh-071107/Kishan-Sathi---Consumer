import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/cart_manager.dart';
import '../products/product_detail_screen.dart';
import '../navigation/main_navigation_screen.dart';

class ProductItem {
  final String id;
  final String name;
  final String subCategory;
  final double price;
  final String unit;
  final String harvestSource;
  final String imagePath;
  final double rating;

  const ProductItem({
    required this.id,
    required this.name,
    required this.subCategory,
    required this.price,
    required this.unit,
    this.harvestSource = 'Fresh from Farm',
    required this.imagePath,
    this.rating = 4.8,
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

  late final Map<String, List<ProductItem>> _categoryProducts;
  late final Map<String, List<String>> _categorySubCategories;

  @override
  void initState() {
    super.initState();
    _initCatalogData();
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
      'vegetables': const [
        ProductItem(
          id: 'v_tomato',
          name: 'Tomato (Desi)',
          subCategory: 'Fruiting',
          price: 24.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/tomato.jpg',
        ),
        ProductItem(
          id: 'v_potato',
          name: 'Potato (Desi)',
          subCategory: 'Root Veggies',
          price: 18.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/potato.jpg',
        ),
        ProductItem(
          id: 'v_onion',
          name: 'Onion (Desi)',
          subCategory: 'Root Veggies',
          price: 20.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/onion.jpg',
        ),
        ProductItem(
          id: 'v_bhindi',
          name: 'Lady Finger / Okra (Bhindi)',
          subCategory: 'Fruiting',
          price: 30.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/okra.jpg',
        ),
        ProductItem(
          id: 'v_cucumber',
          name: 'Cucumber (Kheera)',
          subCategory: 'Gourd & Squash',
          price: 22.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/cucumber.jpg',
        ),
        ProductItem(
          id: 'v_spinach',
          name: 'Fresh Spinach (Palak)',
          subCategory: 'Leafy Greens',
          price: 15.0,
          unit: 'bunch',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/spinach.jpg',
        ),
        ProductItem(
          id: 'v_cauliflower',
          name: 'Cauliflower (Phool Gobhi)',
          subCategory: 'Fruiting',
          price: 28.0,
          unit: 'piece',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/cauliflower.jpg',
        ),
        ProductItem(
          id: 'v_coriander',
          name: 'Fresh Coriander (Dhaniya)',
          subCategory: 'Herbs',
          price: 10.0,
          unit: 'bunch',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/coriander.jpg',
        ),
      ],
      'fruits': const [
        ProductItem(
          id: 'f_papaya',
          name: 'Fresh Farm Papaya',
          subCategory: 'Tropical',
          price: 35.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/papaya.jpg',
        ),
        ProductItem(
          id: 'f_banana',
          name: 'Robusta Banana (Kela)',
          subCategory: 'Tropical',
          price: 40.0,
          unit: 'dozen',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/banana.jpg',
        ),
        ProductItem(
          id: 'f_apple',
          name: 'Shimla Royal Apple',
          subCategory: 'Seasonal',
          price: 110.0,
          unit: 'kg',
          harvestSource: 'Direct Orchard',
          imagePath: 'assets/images/products/apple.jpg',
        ),
        ProductItem(
          id: 'f_orange',
          name: 'Nagpur Orange (Santra)',
          subCategory: 'Citrus',
          price: 60.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/orange.jpg',
        ),
        ProductItem(
          id: 'f_pomegranate',
          name: 'Bhagwa Pomegranate (Anaar)',
          subCategory: 'Seasonal',
          price: 95.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/pomegranate.jpg',
        ),
      ],
      'grains': const [
        ProductItem(
          id: 'g_wheat',
          name: 'Sharbati Wheat Grain',
          subCategory: 'Wheat & Atta',
          price: 42.0,
          unit: 'kg',
          harvestSource: 'MP Farm Harvest',
          imagePath: 'assets/images/products/wheat.jpg',
        ),
        ProductItem(
          id: 'g_atta',
          name: 'Stone Ground Whole Wheat Atta',
          subCategory: 'Wheat & Atta',
          price: 45.0,
          unit: 'kg',
          harvestSource: 'Freshly Milled',
          imagePath: 'assets/images/products/wheat.jpg',
        ),
        ProductItem(
          id: 'g_rice',
          name: 'Wada Kolam Rice',
          subCategory: 'Rice',
          price: 58.0,
          unit: 'kg',
          harvestSource: 'Direct Farm Harvest',
          imagePath: 'assets/images/products/rice.jpg',
        ),
        ProductItem(
          id: 'g_basmati',
          name: 'Traditional Basmati Rice',
          subCategory: 'Basmati',
          price: 95.0,
          unit: 'kg',
          harvestSource: 'Punjab Agro Hub',
          imagePath: 'assets/images/products/rice.jpg',
        ),
      ],
      'pulses': const [
        ProductItem(
          id: 'p_moong',
          name: 'Unpolished Yellow Moong Dal',
          subCategory: 'Moong Dal',
          price: 85.0,
          unit: 'kg',
          harvestSource: 'Vidarbha Organic',
          imagePath: 'assets/images/products/moong_dal.jpg',
        ),
        ProductItem(
          id: 'p_toor',
          name: 'Desi Toor Dal (Arhar)',
          subCategory: 'Toor Dal',
          price: 125.0,
          unit: 'kg',
          harvestSource: 'Latur Farm Harvest',
          imagePath: 'assets/images/products/toor_dal.jpg',
        ),
        ProductItem(
          id: 'p_chana',
          name: 'Desi Brown Chana',
          subCategory: 'Chana Dal',
          price: 68.0,
          unit: 'kg',
          harvestSource: 'Fresh from Farm',
          imagePath: 'assets/images/products/chana.jpg',
        ),
        ProductItem(
          id: 'p_urad',
          name: 'Whole Black Urad Dal',
          subCategory: 'Urad Dal',
          price: 92.0,
          unit: 'kg',
          harvestSource: 'Unpolished Natural',
          imagePath: 'assets/images/products/chana.jpg',
        ),
      ],
      'spices': const [
        ProductItem(
          id: 's_turmeric',
          name: 'Salem Pure Turmeric Powder',
          subCategory: 'Turmeric & Chilli',
          price: 55.0,
          unit: '250g',
          harvestSource: 'High Curcumin (5%)',
          imagePath: 'assets/images/products/turmeric.jpg',
        ),
        ProductItem(
          id: 's_chilli',
          name: 'Guntur Red Chilli Powder',
          subCategory: 'Turmeric & Chilli',
          price: 60.0,
          unit: '250g',
          harvestSource: 'Direct from Andhra Farms',
          imagePath: 'assets/images/products/chilli.jpg',
        ),
        ProductItem(
          id: 's_cumin',
          name: 'Unpolished Cumin Seeds (Jeera)',
          subCategory: 'Whole Spices',
          price: 85.0,
          unit: '200g',
          harvestSource: 'Gujarat Origin',
          imagePath: 'assets/images/products/cumin.jpg',
        ),
        ProductItem(
          id: 's_coriander_p',
          name: 'Aromatic Coriander Powder',
          subCategory: 'Ground Powders',
          price: 45.0,
          unit: '250g',
          harvestSource: 'Freshly Ground',
          imagePath: 'assets/images/products/coriander.jpg',
        ),
      ],
      'oils': const [
        ProductItem(
          id: 'o_mustard',
          name: 'Cold-Pressed Yellow Mustard Oil',
          subCategory: 'Mustard Oil',
          price: 140.0,
          unit: '500ml',
          harvestSource: 'Traditional Wooden Ghani',
          imagePath: 'assets/images/products/oil.jpg',
        ),
        ProductItem(
          id: 'o_groundnut',
          name: 'Cold-Pressed Groundnut Oil',
          subCategory: 'Groundnut Oil',
          price: 165.0,
          unit: '500ml',
          harvestSource: 'Wood Pressed Pure',
          imagePath: 'assets/images/products/oil.jpg',
        ),
        ProductItem(
          id: 'o_sesame',
          name: 'Pure Sesame / Til Oil (Ghani)',
          subCategory: 'Sesame Oil',
          price: 180.0,
          unit: '500ml',
          harvestSource: 'Cold Pressed Farm Seed',
          imagePath: 'assets/images/products/oil.jpg',
        ),
        ProductItem(
          id: 'o_coconut',
          name: 'Virgin Cold-Pressed Coconut Oil',
          subCategory: 'Coconut Oil',
          price: 195.0,
          unit: '500ml',
          harvestSource: 'Kerala Farm Harvest',
          imagePath: 'assets/images/products/oil.jpg',
        ),
      ],
      'millets': const [
        ProductItem(
          id: 'm_ragi',
          name: 'Organic Finger Millet (Ragi / Nachni)',
          subCategory: 'Ragi (Finger)',
          price: 52.0,
          unit: 'kg',
          harvestSource: 'Superfood Shree Anna',
          imagePath: 'assets/images/products/millets.jpg',
        ),
        ProductItem(
          id: 'm_jowar',
          name: 'Maldandi Jowar Grain (Sorghum)',
          subCategory: 'Jowar (Sorghum)',
          price: 48.0,
          unit: 'kg',
          harvestSource: 'Solapur Farm Harvest',
          imagePath: 'assets/images/products/millets.jpg',
        ),
        ProductItem(
          id: 'm_bajra',
          name: 'Desi Pearl Millet (Bajra)',
          subCategory: 'Bajra (Pearl)',
          price: 38.0,
          unit: 'kg',
          harvestSource: 'Rajasthan Harvest',
          imagePath: 'assets/images/products/millets.jpg',
        ),
      ],
      'dry_fruits': const [
        ProductItem(
          id: 'df_almond',
          name: 'California Almonds (Badam Giri)',
          subCategory: 'Almonds (Badam)',
          price: 190.0,
          unit: '250g',
          harvestSource: 'Premium Grade A',
          imagePath: 'assets/images/products/almonds.jpg',
        ),
        ProductItem(
          id: 'df_cashew',
          name: 'W240 Whole Cashews (Kaju)',
          subCategory: 'Cashews (Kaju)',
          price: 210.0,
          unit: '250g',
          harvestSource: 'Konkan Origin',
          imagePath: 'assets/images/products/cashews.jpg',
        ),
        ProductItem(
          id: 'df_walnut',
          name: 'Kashmiri Walnut Kernels (Akhrot)',
          subCategory: 'Walnuts',
          price: 240.0,
          unit: '250g',
          harvestSource: 'Kashmir Valley Harvest',
          imagePath: 'assets/images/products/walnuts.jpg',
        ),
      ],
      'organic': const [
        ProductItem(
          id: 'org_methi',
          name: 'Organic Fresh Fenugreek (Methi)',
          subCategory: 'Organic Greens',
          price: 16.0,
          unit: 'bunch',
          harvestSource: 'NPOP Certified Organic',
          imagePath: 'assets/images/products/fenugreek.jpg',
        ),
        ProductItem(
          id: 'org_spinach',
          name: 'Organic Spinach (Palak)',
          subCategory: 'Organic Greens',
          price: 18.0,
          unit: 'bunch',
          harvestSource: 'Zero Pesticide Farm',
          imagePath: 'assets/images/products/spinach.jpg',
        ),
        ProductItem(
          id: 'org_mint',
          name: 'Fresh Organic Mint (Pudina)',
          subCategory: 'Herbs',
          price: 12.0,
          unit: 'bunch',
          harvestSource: 'Direct Farm Harvest',
          imagePath: 'assets/images/products/mint.jpg',
        ),
      ],
      'flowers': const [
        ProductItem(
          id: 'fl_marigold',
          name: 'Orange Marigold Blooms (Genda)',
          subCategory: 'Puja Flowers',
          price: 30.0,
          unit: '250g',
          harvestSource: 'Freshly Plucked Today',
          imagePath: 'assets/images/products/flowers.jpg',
        ),
        ProductItem(
          id: 'fl_rose',
          name: 'Desi Fragrant Red Roses',
          subCategory: 'Fresh Blooms',
          price: 40.0,
          unit: 'pack of 10',
          harvestSource: 'Polyhouse Farm',
          imagePath: 'assets/images/products/flowers.jpg',
        ),
        ProductItem(
          id: 'fl_tulsi',
          name: 'Holy Basil (Krishna Tulsi Plant)',
          subCategory: 'Nursery Plants',
          price: 45.0,
          unit: 'potted plant',
          harvestSource: 'Nursery Certified',
          imagePath: 'assets/images/products/flowers.jpg',
        ),
      ],
      'dairy': const [
        ProductItem(
          id: 'd_milk',
          name: 'Pure Desi Gir Cow Milk (A2)',
          subCategory: 'Desi Cow Milk (A2)',
          price: 32.0,
          unit: '500ml',
          harvestSource: 'Gir Gaushala Farm',
          imagePath: 'assets/images/products/milk.jpg',
        ),
        ProductItem(
          id: 'd_ghee',
          name: 'Bilona Desi Cow Ghee (A2)',
          subCategory: 'Pure Ghee',
          price: 390.0,
          unit: '250ml',
          harvestSource: 'Traditional Vedic Bilona',
          imagePath: 'assets/images/products/ghee.jpg',
        ),
        ProductItem(
          id: 'd_paneer',
          name: 'Fresh Malai Paneer',
          subCategory: 'Fresh Paneer',
          price: 75.0,
          unit: '200g',
          harvestSource: 'Made from Pure Milk',
          imagePath: 'assets/images/products/paneer.jpg',
        ),
      ],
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
                child: filteredItems.isEmpty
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
                                                item.harvestSource,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF136B3B),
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

                                // Add / Stepper Button (Solid Green #136B3B)
                                if (qty == 0)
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
