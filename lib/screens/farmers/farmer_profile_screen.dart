import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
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
    this.fpo = 'Jaipur Kisan Producer Co. (FPO #204)',
    this.landArea = '6.5 Acres',
    this.specialtyCrops = const ['Wheat', 'Paddy Rice', 'Tomato', 'Potato'],
  });
}

class FarmerProfileScreen extends StatefulWidget {
  final FarmerModel? farmer;
  final String? farmerId;

  const FarmerProfileScreen({
    super.key,
    this.farmer,
    this.farmerId,
  });

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  FarmerModel? _farmer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.farmer != null) {
      _farmer = widget.farmer;
      _isLoading = false;
    } else {
      _fetchFarmerProfile(widget.farmerId ?? 'farmer_demo');
    }
  }

  Future<void> _fetchFarmerProfile(String id) async {
    try {
      final res = await ApiService().get('/farmers/$id/profile');
      if (res != null && mounted) {
        final Map<String, dynamic> data = res is Map<String, dynamic> ? res : {};
        final crops = (data['specialtyCrops'] as List?)?.map((e) => e.toString()).toList() ??
            ['Wheat', 'Paddy Rice', 'Tomato', 'Potato'];

        setState(() {
          _farmer = FarmerModel(
            id: data['id']?.toString() ?? id,
            name: data['name']?.toString() ?? 'Suresh Kumar',
            village: data['village']?.toString() ?? 'Village: Chomu, Jaipur, Rajasthan',
            rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
            ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 148,
            experienceYears: (data['experienceYears'] as num?)?.toInt() ?? 12,
            bio: data['bio']?.toString() ??
                'Progressive farmer practicing integrated crop management with e-NAM quality standards.',
            imagePath: 'assets/images/farmer_portrait.jpg',
            fpo: data['fpo']?.toString() ?? 'Jaipur Kisan Producer Co. (FPO #204)',
            landArea: data['landArea']?.toString() ?? '6.5 Acres',
            specialtyCrops: crops,
          );
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _farmer = const FarmerModel(
            id: 'farmer_demo',
            name: 'Suresh Kumar',
            village: 'Village: Chomu, Jaipur, Rajasthan',
            rating: 4.8,
            ratingCount: 148,
            experienceYears: 12,
            bio: 'Progressive farmer practicing integrated crop management with e-NAM quality standards.',
            imagePath: 'assets/images/farmer_portrait.jpg',
            fpo: 'Jaipur Kisan Producer Co. (FPO #204)',
            landArea: '6.5 Acres',
            specialtyCrops: ['Wheat', 'Paddy Rice', 'Tomato', 'Potato'],
          );
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToFarmerProducts() {
    final farmerName = _farmer?.name ?? 'Farmer';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryProductListScreen(
          categoryId: 'vegetables',
          categoryTitle: "$farmerName's Fresh Harvest",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _farmer == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF8F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFAF8F5),
          elevation: 0,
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
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF136B3B)),
        ),
      );
    }

    final farmer = _farmer!;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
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
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF136B3B),
                                border: Border.all(color: const Color(0xFFD4EAD9), width: 2.5),
                              ),
                              child: const Icon(Icons.person_rounded, color: Colors.white, size: 42),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    farmer.name,
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF17281E),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    farmer.village,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      color: const Color(0xFF5D7063),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                                      const SizedBox(width: 3),
                                      Text(
                                        farmer.rating.toString(),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF17281E),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '(${farmer.ratingCount} reviews)',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11.5,
                                          color: const Color(0xFF76897D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFF1EDE4)),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Farm & Producer Details',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF17281E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              farmer.fpo,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFF136B3B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Total Cultivated Land: ${farmer.landArea}',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: const Color(0xFF4C5E52),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Specialty Produce',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF17281E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: farmer.specialtyCrops.map((crop) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFC8E6C9)),
                                ),
                                child: Text(
                                  crop,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF136B3B),
                                  ),
                                ),
                              )).toList(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'About the Farmer',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF17281E),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              farmer.bio,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFF4B5E51),
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildFeatureBadge(Icons.eco_rounded, '${farmer.experienceYears}+ Years Farming'),
                                _buildFeatureBadge(Icons.verified_user_rounded, 'e-NAM Quality Certified'),
                                _buildFeatureBadge(Icons.agriculture_rounded, 'Registered Farmer'),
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
