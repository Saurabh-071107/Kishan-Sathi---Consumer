import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../categories/category_product_list_screen.dart';

class FarmerModel {
  final String id;
  final String name;
  final String village;
  final double rating;
  final int ratingCount;
  final int experienceYears;
  final String bio;
  final String imagePath;
  final String fpo;
  final String landArea;
  final List<String> specialtyCrops;

  const FarmerModel({
    required this.id,
    required this.name,
    required this.village,
    required this.rating,
    required this.ratingCount,
    required this.experienceYears,
    required this.bio,
    required this.imagePath,
    this.fpo = 'Khed Farmers Producer Co. (FPO #419)',
    this.landArea = '4.5 Acres',
    this.specialtyCrops = const ['Desi Tomato', 'Desi Potato', 'Desi Onion', 'Okra'],
  });
}

class FarmerProfileScreen extends StatefulWidget {
  final FarmerModel? farmer;

  const FarmerProfileScreen({
    super.key,
    this.farmer,
  });

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  late final FarmerModel _farmer;

  @override
  void initState() {
    super.initState();
    _farmer = widget.farmer ??
        const FarmerModel(
          id: 'farmer_ramlal',
          name: 'Ramlal Yadav',
          village: 'Village: Khed, Pune, Maharashtra',
          rating: 4.8,
          ratingCount: 266,
          experienceYears: 10,
          bio:
              'I have been practicing natural organic farming for over 10 years. All our produce is 100% chemical-free, nutrient-rich, and directly harvested for your kitchen.',
          imagePath: 'assets/images/farmer_portrait.jpg',
        );
  }

  void _navigateToFarmerProducts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CategoryProductListScreen(
          categoryId: 'vegetables',
          categoryTitle: "Ramlal's Fresh Harvest",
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
          'Our Farmers',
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                // Main Farmer Card (Faithfully matching the attached mockup)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Farmer Portrait Hero Image in Lush Field
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Farm Field Background
                              Image.asset(
                                'assets/images/home/header_farm_bg.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: const Color(0xFFC8E6C9),
                                ),
                              ),
                              // Farmer Image
                              Image.asset(
                                _farmer.imagePath,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (context, error, stackTrace) => Image.asset(
                                  'assets/images/home/header_farmer.png',
                                  fit: BoxFit.contain,
                                  alignment: Alignment.bottomCenter,
                                  errorBuilder: (context, error, stackTrace) => const Center(
                                    child: Icon(Icons.person_rounded, size: 80, color: Color(0xFF136B3B)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 2. Farmer Details Section
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Farmer Name
                            Text(
                              _farmer.name,
                              style: GoogleFonts.poppins(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1B241E),
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Village / Location
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 15,
                                  color: Color(0xFF136B3B),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _farmer.village,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            // Star Rating & Reviews
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFFA000),
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_farmer.rating.toStringAsFixed(1)} (${_farmer.ratingCount} Ratings)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1F2421),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),
                            const Divider(color: Color(0xFFF0ECE1), height: 1, thickness: 1),
                            const SizedBox(height: 14),

                            // Farmer Bio / Story Quote
                            Text(
                              _farmer.bio,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.5,
                                color: const Color(0xFF37474F),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Badges (Natural Farming & Direct Harvest)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildFeatureBadge(Icons.eco_rounded, '10+ Years Natural Farming'),
                                _buildFeatureBadge(Icons.verified_user_rounded, '100% Chemical Free'),
                                _buildFeatureBadge(Icons.agriculture_rounded, 'FPO #419 Certified'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),

          // Bottom Sticky Button (Matching reference mockup: "View Farmer's Produce")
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
                  onPressed: _navigateToFarmerProducts,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF136B3B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "View Farmer's Products",
                    style: GoogleFonts.poppins(
                      fontSize: 15.5,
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

  Widget _buildFeatureBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF136B3B)),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF136B3B),
            ),
          ),
        ],
      ),
    );
  }
}
