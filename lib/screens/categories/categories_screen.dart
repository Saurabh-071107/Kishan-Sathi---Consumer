import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import 'category_product_list_screen.dart';

class CategoryItem {
  final String id;
  final String title;
  final String subtitle;
  final String? imagePath;
  final IconData? icon;
  final Color? iconBgColor;
  final Color? iconColor;
  final String itemCount;
  final bool isSpecial;

  const CategoryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imagePath,
    this.icon,
    this.iconBgColor,
    this.iconColor,
    this.itemCount = '20+ Products',
    this.isSpecial = false,
  });
}

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchOpen = false;
  String _searchQuery = '';

  final List<CategoryItem> _allCategories = const [
    CategoryItem(
      id: 'vegetables',
      title: 'Vegetables',
      subtitle: 'Fresh farm harvest',
      imagePath: 'assets/images/categories/vegetables.png',
      itemCount: '45+ Items',
    ),
    CategoryItem(
      id: 'fruits',
      title: 'Fruits',
      subtitle: 'Seasonal & orchard fresh',
      imagePath: 'assets/images/categories/fruits.png',
      itemCount: '30+ Items',
    ),
    CategoryItem(
      id: 'grains',
      title: 'Food Grains',
      subtitle: 'Wheat, Rice & Atta',
      imagePath: 'assets/images/categories/grains.png',
      itemCount: '18+ Items',
    ),
    CategoryItem(
      id: 'pulses',
      title: 'Pulses & Lentils',
      subtitle: 'Unpolished Dals',
      imagePath: 'assets/images/categories/pulses.png',
      itemCount: '25+ Items',
    ),
    CategoryItem(
      id: 'spices',
      title: 'Spices & Herbs',
      subtitle: 'Pure farm spices',
      imagePath: 'assets/images/categories/spices.png',
      itemCount: '35+ Items',
    ),
    CategoryItem(
      id: 'oils',
      title: 'Cold-Pressed Oils',
      subtitle: 'Wood pressed Ghani oils',
      imagePath: 'assets/images/categories/oils.png',
      itemCount: '12+ Items',
    ),
    CategoryItem(
      id: 'millets',
      title: 'Millets (Shree Anna)',
      subtitle: 'Ragi, Jowar & Bajra',
      imagePath: 'assets/images/categories/millets.png',
      itemCount: '15+ Items',
    ),
    CategoryItem(
      id: 'dry_fruits',
      title: 'Dry Fruits & Nuts',
      subtitle: 'Almonds, Cashews & Walnuts',
      imagePath: 'assets/images/categories/dry_fruits.png',
      itemCount: '20+ Items',
    ),
    CategoryItem(
      id: 'organic',
      title: 'Organic Greens',
      subtitle: 'Chemical-free fresh greens',
      imagePath: 'assets/images/categories/organic.png',
      itemCount: '15+ Items',
    ),
    CategoryItem(
      id: 'flowers',
      title: 'Flowers & Plants',
      subtitle: 'Blooms & Nursery Plants',
      imagePath: 'assets/images/categories/flowers.png',
      itemCount: '25+ Items',
    ),
    CategoryItem(
      id: 'dairy',
      title: 'Dairy & Milk',
      subtitle: 'Desi Cow A2 Milk & Ghee',
      imagePath: 'assets/images/categories/dairy.png',
      itemCount: '10+ Items',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToCategoryProducts(CategoryItem cat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryProductListScreen(
          categoryId: cat.id,
          categoryTitle: cat.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = _allCategories.where((cat) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return cat.title.toLowerCase().contains(q) ||
          cat.subtitle.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5), // Light warm natural background
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: _isSearchOpen
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: GoogleFonts.poppins(
                  color: AppColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  hintStyle: GoogleFonts.poppins(
                    color: AppColors.textMuted,
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim();
                  });
                },
              )
            : Text(
                'Categories',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearchOpen ? Icons.close_rounded : Icons.search_rounded,
              color: AppColors.textDark,
              size: 24,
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
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          int crossAxisCount = 3;
          double childAspectRatio = 0.84;

          if (width >= 900) {
            crossAxisCount = 6;
            childAspectRatio = 0.88;
          } else if (width >= 600) {
            crossAxisCount = 4;
            childAspectRatio = 0.86;
          } else if (width < 360) {
            crossAxisCount = 2;
            childAspectRatio = 0.90;
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Top subtitle
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Fresh Produce Directly from Farmers',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '⚡ 5 min delivery',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Categories Grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: childAspectRatio,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final cat = filteredCategories[index];
                      return _buildCategoryCard(cat);
                    },
                    childCount: filteredCategories.length,
                  ),
                ),
              ),

              // Farmer Banner at bottom
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 115),
                  child: _buildFarmerSupportBanner(width),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryCard(CategoryItem cat) {
    return InkWell(
      onTap: () => _navigateToCategoryProducts(cat),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Category Image
            Expanded(
              child: Center(
                child: cat.imagePath != null
                    ? Image.asset(
                        cat.imagePath!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          cat.icon ?? Icons.eco_rounded,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      )
                    : Icon(
                        cat.icon ?? Icons.eco_rounded,
                        color: AppColors.primary,
                        size: 36,
                      ),
              ),
            ),
            const SizedBox(height: 6),

            // Title
            Text(
              cat.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),

            // Item count badge
            Text(
              cat.itemCount,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF136B3B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmerSupportBanner(double width) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD3E7C5), width: 1.2),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF1F8E9),
            Color(0xFFE8F5E9),
            Color(0xFFDCEDC8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                16,
                width > 380 ? 140 : 100,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Support Local Farmers, Build a Stronger India',
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1B5E20),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Direct harvest, 100% fair pricing, pure farm quality',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textMedium,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 6,
              bottom: 0,
              top: 0,
              child: Image.asset(
                'assets/images/categories/farmer_banner.png',
                height: 110,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
