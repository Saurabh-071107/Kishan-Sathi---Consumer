import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/auth_manager.dart';
import '../../core/state/cart_manager.dart';
import '../categories/categories_screen.dart';
import '../categories/category_product_list_screen.dart';
import '../farmers/farmer_profile_screen.dart';
import '../orders/delivery_tracking_screen.dart';
import '../products/product_detail_screen.dart';
import '../navigation/main_navigation_screen.dart';
import '../../core/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToCategories;
  final VoidCallback? onNavigateToCart;

  const HomeScreen({
    super.key,
    this.onNavigateToCategories,
    this.onNavigateToCart,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedLocation = 'Jaipur Central Hub';
  String _selectedPincode = '302001';
  bool _isLocating = false;
  bool _isTrackingExpanded = true;
  final CartManager _cartManager = CartManager.instance;
  final Set<String> _notifiedProductIds = {};
  Timer? _orderPollTimer;
  
  bool _isLoadingProducts = true;
  List<Map<String, dynamic>> _popularProducts = [];
  Map<String, dynamic>? _activeOrder;

  @override
  void initState() {
    super.initState();
    _selectedPincode = AuthManager.instance.selectedPincode;
    _selectedLocation = '${AuthManager.instance.selectedPincode} - ${AuthManager.instance.darkstoreName}';
    AuthManager.instance.addListener(_onAuthChanged);
    _detectGPSLocation(showSnackbar: false);
    _fetchPopularProducts();
    _fetchActiveOrder();

    // Poll for live darkstore order updates every 4 seconds
    _orderPollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        _fetchActiveOrder();
      }
    });
  }

  void _onAuthChanged() {
    if (mounted) {
      setState(() {
        _selectedPincode = AuthManager.instance.selectedPincode;
        _selectedLocation = '${AuthManager.instance.selectedPincode} - ${AuthManager.instance.darkstoreName}';
      });
      _fetchPopularProducts();
      _fetchActiveOrder();
    }
  }

  @override
  void dispose() {
    _orderPollTimer?.cancel();
    AuthManager.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  Future<void> _fetchActiveOrder() async {
    try {
      final orders = await ApiService().get('/consumers/orders') as List<dynamic>?;
      if (orders != null && orders.isNotEmpty) {
        final active = orders.firstWhere(
          (o) => o['status'] == 'pending' || o['status'] == 'in_progress' || o['status'] == 'processing' || o['status'] == 'dispatched',
          orElse: () => null,
        );
        if (mounted) {
          setState(() {
            _activeOrder = active != null ? Map<String, dynamic>.from(active as Map) : null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _activeOrder = null;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _activeOrder = null;
        });
      }
    }
  }

  Future<void> _fetchPopularProducts() async {
    try {
      final activeDarkstoreId = AuthManager.instance.darkstoreId;
      final products = await ApiService().getProduce(darkstoreId: activeDarkstoreId);
      setState(() {
        _popularProducts = List<Map<String, dynamic>>.from(products.map((p) {
          final isOutOfStock = p['is_available'] == false ||
              p['status'] == 'Out of Stock' ||
              ((p['available_qty'] as num?)?.toDouble() ?? 10) <= 0;
          final price = (p['price_per_unit'] as num?)?.toDouble() ??
              (p['price_per_kg'] as num?)?.toDouble() ??
              24.0;
          final prodName = p['product_name']?.toString() ?? 'Produce';
          return {
            'id': p['id']?.toString() ?? '1',
            'name': prodName,
            'price': '₹${price.toStringAsFixed(0)}',
            'raw_price': price,
            'unit': '/ ${p['unit'] ?? "1 kg"}',
            'raw_unit': p['unit'] ?? 'kg',
            'farmer': p['farmer_name'] ?? 'Local Fresh Hub',
            'image': _getImageForCategory(prodName),
            'is_available': !isOutOfStock,
            'available_qty': (p['available_qty'] as num?)?.toDouble() ?? 0.0,
            'status': p['status']?.toString() ?? (isOutOfStock ? 'Out of Stock' : 'In Stock'),
            'darkstore_id': p['darkstore_id']?.toString() ?? activeDarkstoreId,
            'darkstore_name': p['darkstore_name']?.toString() ?? AuthManager.instance.darkstoreName,
          };
        })).take(8).toList();
        _isLoadingProducts = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingProducts = false;
      });
    }
  }

  void _handleNotifyMe(Map<String, dynamic> prod) async {
    final id = prod['id'] as String;
    setState(() {
      _notifiedProductIds.add(id);
    });
    try {
      await ApiService().requestStockNotification(
        darkstoreId: prod['darkstore_id']?.toString() ?? AuthManager.instance.darkstoreId,
        productName: prod['name'] as String,
        itemId: id,
        consumerPhone: AuthManager.instance.userPhone,
        consumerName: AuthManager.instance.userName,
      );
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🔔 Notification set for ${prod['name']}! We will alert you when stock arrives at ${prod['darkstore_name'] ?? AuthManager.instance.darkstoreName}.'),
        backgroundColor: const Color(0xFF136B3B),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _getImageForCategory(String? cat) {
    if (cat == null) return 'assets/images/products/tomato.jpg';
    final lower = cat.toLowerCase();
    if (lower.contains('tomato')) return 'assets/images/products/tomato.jpg';
    if (lower.contains('potato') || lower.contains('aloo')) return 'assets/images/products/potato.jpg';
    if (lower.contains('onion') || lower.contains('pyaz')) return 'assets/images/products/onion.jpg';
    if (lower.contains('banana') || lower.contains('kela')) return 'assets/images/products/banana.jpg';
    if (lower.contains('apple') || lower.contains('seb')) return 'assets/images/products/apple.jpg';
    if (lower.contains('papaya')) return 'assets/images/products/papaya.jpg';
    if (lower.contains('veg')) return 'assets/images/products/tomato.jpg';
    if (lower.contains('fruit')) return 'assets/images/products/papaya.jpg';
    if (lower.contains('grain') || lower.contains('wheat') || lower.contains('atta')) return 'assets/images/products/wheat.jpg';
    if (lower.contains('rice') || lower.contains('chawal')) return 'assets/images/products/rice.jpg';
    if (lower.contains('milk') || lower.contains('dairy') || lower.contains('ghee')) return 'assets/images/products/milk.jpg';
    if (lower.contains('oil') || lower.contains('mustard')) return 'assets/images/products/oil.jpg';
    if (lower.contains('pulse') || lower.contains('dal')) return 'assets/images/products/moong_dal.jpg';
    return 'assets/images/products/tomato.jpg';
  }

  Future<void> _detectGPSLocation({bool showSnackbar = true}) async {
    setState(() => _isLocating = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLocating = false;
          _selectedLocation = '411001 - Kothrud, Pune';
          _selectedPincode = '411001';
        });
        if (showSnackbar && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location services disabled. Using default area (Deliver in 5 min)'),
              backgroundColor: AppColors.accentOrange,
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLocating = false;
            _selectedLocation = '411001 - Kothrud, Pune';
            _selectedPincode = '411001';
          });
          if (showSnackbar && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location permission denied. Enter pincode manually.'),
                backgroundColor: AppColors.accentOrange,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLocating = false;
          _selectedLocation = '411001 - Kothrud, Pune';
          _selectedPincode = '411001';
        });
        if (showSnackbar && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions permanently denied. Enter pincode manually.'),
              backgroundColor: AppColors.accentOrange,
            ),
          );
        }
        return;
      }

      // Fetch actual GPS coordinates
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      setState(() {
        _isLocating = false;
        _selectedLocation = 'GPS (${position.latitude.toStringAsFixed(3)}, ${position.longitude.toStringAsFixed(3)}) - Live Location';
        _selectedPincode = '411001';
      });

      if (showSnackbar && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS Location detected! Deliver in 5 min from nearest farm center ⚡'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLocating = false;
        _selectedLocation = '411001 - Kothrud, Pune';
        _selectedPincode = '411001';
      });
      if (showSnackbar && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location detected (Deliver in 5 min)'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  void _incrementProduct(String id, [Map<String, dynamic>? prod]) {
    final name = prod != null ? (prod['name'] as String) : 'Farm Produce';
    final priceStr = prod != null ? (prod['price'] as String).replaceAll('₹', '') : '24';
    final price = double.tryParse(priceStr) ?? 24.0;
    final unit = prod != null ? (prod['unit'] as String).replaceAll('/ ', '') : '1 kg';
    final image = prod != null ? (prod['image'] as String) : 'assets/images/products/tomato.jpg';
    final farmer = prod != null ? (prod['farmer'] as String) : 'Fresh from Farm';

    _cartManager.addItem(
      id: id,
      name: name,
      packSize: unit,
      unitPrice: price,
      imagePath: image,
      weightPerUnit: unit,
      harvestSource: farmer,
      quantity: 1,
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $name to basket!'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _decrementProduct(String id) {
    _cartManager.decrementItem(id);
  }

  void _showLocationAndPincodeDialog() {
    final pincodeController = TextEditingController(text: _selectedPincode);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Location & Pincode',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'Deliver in 5 min from nearest farm center',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // PIN Code Input field
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(Icons.pin_drop_outlined, color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: pincodeController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                        decoration: const InputDecoration(
                          hintText: 'Enter 6-digit delivery pincode',
                          counterText: '',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final val = pincodeController.text.trim();
                        if (val.length == 6) {
                          await AuthManager.instance.resolveAndSetDarkstore(val);
                          setState(() {
                            _selectedPincode = val;
                            _selectedLocation = '$val - ${AuthManager.instance.darkstoreName}';
                          });
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Connected to ${AuthManager.instance.darkstoreName} (Deliver in 5 min)'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                          _fetchPopularProducts();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Apply',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Actual GPS Auto-Detection Card
              InkWell(
                onTap: () async {
                  Navigator.pop(context);
                  await _detectGPSLocation(showSnackbar: true);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: _isLocating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.my_location_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Use Actual GPS Location',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1B5E20),
                              ),
                            ),
                            Text(
                              'Auto-detect current coordinates & nearest farm hub',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: AppColors.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.primary),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Quick Darkstore Hub Selector
              Text(
                'Select Area Darkstore Hub',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),

              ...[
                {
                  'id': 'ds_jaipur_001',
                  'name': 'Jaipur Central Hub',
                  'district': 'Jaipur',
                  'pincode': '302001',
                },
                {
                  'id': 'ds_jodhpur_001',
                  'name': 'Jodhpur Mandore Hub',
                  'district': 'Jodhpur',
                  'pincode': '342001',
                },
                {
                  'id': 'ds_kota_001',
                  'name': 'Kota Chambal Hub',
                  'district': 'Kota',
                  'pincode': '324001',
                },
                {
                  'id': 'ds_ajmer_001',
                  'name': 'Ajmer City Hub',
                  'district': 'Ajmer',
                  'pincode': '305001',
                },
                {
                  'id': 'ds_udaipur_001',
                  'name': 'Udaipur Mewar Hub',
                  'district': 'Udaipur',
                  'pincode': '313001',
                },
              ].map((ds) {
                final isSelected = AuthManager.instance.darkstoreId == ds['id'];
                return InkWell(
                  onTap: () async {
                    await AuthManager.instance.setDarkstore(
                      id: ds['id']!,
                      name: ds['name']!,
                      pincode: ds['pincode']!,
                      district: ds['district']!,
                    );
                    setState(() {
                      _selectedPincode = ds['pincode']!;
                      _selectedLocation = '${ds['pincode']} - ${ds['name']}';
                    });
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Switched to ${ds['name']} (Deliver in 5 min)'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                    _fetchPopularProducts();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFEAF5EE) : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : const Color(0xFFE8EDE4),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          size: 18,
                          color: isSelected ? AppColors.primary : AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ds['name']!,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? AppColors.primary : AppColors.textDark,
                                ),
                              ),
                              Text(
                                'District: ${ds['district']} | Pincode: ${ds['pincode']} (5 Min Delivery)',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Active',
                              style: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F5), // Light warm natural background
      body: SafeArea(
        top: true,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final isWide = maxWidth >= 600;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Bar: "Kisan in! Deliver in 5 min" & Dynamic Pincode/Location
                  _buildQuickCommerceHeader(),

                  // 2. Hero Section with Farm Background & Farmer Character
                  _buildHeroHeader(maxWidth),

                  // 3. Floating Search Bar
                  _buildSearchBar(),

                  const SizedBox(height: 14),

                  // 4. Circular Categories (2 Rows of 5)
                  _buildCategoriesSection(isWide),

                  const SizedBox(height: 16),

                  // 5. Promotional Farmer Support Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildPromoBanner(maxWidth),
                  ),

                  const SizedBox(height: 22),

                  // 6. Most Popular / Best Sellers Section (With Real Images)
                  _buildPopularProductsSection(),

                  const SizedBox(height: 20),

                  // 7. Track Your Order with Lottie Animation (Interactive on Homepage)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildTrackOrderSection(maxWidth),
                  ),

                  const SizedBox(height: 22),

                  // 8. Trust & Value Proposition Badges
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildTrustBadges(),
                  ),

                  const SizedBox(height: 110),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 1. Top Bar: "Kisan in! Deliver in 5 min" & Location/Pincode
  Widget _buildQuickCommerceHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Kisan in! + Deliver in 5 min + Pincode
          Expanded(
            child: InkWell(
              onTap: _showLocationAndPincodeDialog,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top row: Brand & 5 min delivery badge
                    Row(
                      children: [
                        Text(
                          'Kisan in!',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE67A28), Color(0xFFF59E0B)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withValues(alpha: 0.25),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.bolt_rounded, size: 13, color: Colors.white),
                              const SizedBox(width: 2),
                              Text(
                                'Deliver in 5 min',
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),

                    // Bottom row: Dynamic Location & Pincode
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary,
                          size: 15,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _selectedLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textDark,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Right: Notification Bell & Cart Icon with Badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textDark,
                      size: 24,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No new notifications'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    right: 12,
                    top: 10,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              ListenableBuilder(
                listenable: _cartManager,
                builder: (context, _) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          color: AppColors.textDark,
                          size: 24,
                        ),
                        onPressed: () {
                          if (widget.onNavigateToCart != null) {
                            widget.onNavigateToCart!();
                          } else {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MainNavigationScreen(initialIndex: 2),
                              ),
                              (route) => false,
                            );
                          }
                        },
                      ),
                      if (_cartManager.totalCount > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE67A28),
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Center(
                              child: Text(
                                '${_cartManager.totalCount}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Hero Header with Farm Artwork & Farmer
  Widget _buildHeroHeader(double maxWidth) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFFF3F7EE),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Farm Landscape Background
            Positioned.fill(
              child: Image.asset(
                'assets/images/home/header_farm_bg.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerLeft,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFD1FBA1),
                        Colors.lightGreen.shade300,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Soft gradient overlay for text readability
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.white.withValues(alpha: 0.3),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),

            // Hero Text on Left
            Positioned(
              left: 20,
              top: 24,
              bottom: 20,
              width: maxWidth * 0.55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Namaste!',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Fresh, Pure & Natural Produce Directly from Farmers',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            // Farmer Character on Right
            Positioned(
              right: 6,
              bottom: 0,
              top: 8,
              child: Image.asset(
                'assets/images/home/header_farmer.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Floating Search Bar
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFE5E2D8), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: AppColors.textMedium,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'What are you looking for?',
                style: GoogleFonts.poppins(
                  color: AppColors.textSubtle,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.mic_none_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Voice search listening...'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // 4. Circular Categories (2 Rows of 5 items)
  Widget _buildCategoriesSection(bool isWide) {
    final categories = [
      {'id': 'vegetables', 'title': 'Vegetables', 'image': 'assets/images/categories/vegetables.png', 'bg': const Color(0xFFEAF5EE)},
      {'id': 'fruits', 'title': 'Fruits', 'image': 'assets/images/categories/fruits.png', 'bg': const Color(0xFFFEF3E7)},
      {'id': 'grains', 'title': 'Grains', 'image': 'assets/images/categories/grains.png', 'bg': const Color(0xFFFFF7E6)},
      {'id': 'pulses', 'title': 'Pulses', 'image': 'assets/images/categories/pulses.png', 'bg': const Color(0xFFFAF1E8)},
      {'id': 'spices', 'title': 'Spices', 'image': 'assets/images/categories/spices.png', 'bg': const Color(0xFFFBECE8)},
      {'id': 'dairy', 'title': 'Dairy & Milk', 'image': 'assets/images/categories/dairy.png', 'bg': const Color(0xFFF3F4F6)},
      {'id': 'oils', 'title': 'Oils', 'image': 'assets/images/categories/oils.png', 'bg': const Color(0xFFFEF9E7)},
      {'id': 'millets', 'title': 'Millets', 'image': 'assets/images/categories/millets.png', 'bg': const Color(0xFFF5EFE6)},
      {'id': 'organic', 'title': 'Organic', 'image': 'assets/images/categories/organic.png', 'bg': const Color(0xFFE8F5E9)},
      {'id': 'all', 'title': 'View All', 'image': null, 'bg': const Color(0xFFF2EAF8), 'isMore': true},
    ];

    final row1 = categories.sublist(0, 5);
    final row2 = categories.sublist(5, 10);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: row1.map((cat) => Expanded(child: _buildCategoryCircleItem(cat))).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: row2.map((cat) => Expanded(child: _buildCategoryCircleItem(cat))).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCircleItem(Map<String, dynamic> cat) {
    final isMore = cat['isMore'] == true;

    return InkWell(
      onTap: () {
        if (isMore) {
          if (widget.onNavigateToCategories != null) {
            widget.onNavigateToCategories!();
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CategoriesScreen()),
            );
          }
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryProductListScreen(
                categoryId: cat['id'] as String,
                categoryTitle: cat['title'] as String,
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: cat['bg'] as Color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(2),
              child: isMore
                  ? const Icon(
                      Icons.more_horiz_rounded,
                      color: Color(0xFF7B1FA2),
                      size: 28,
                    )
                  : Image.asset(
                      cat['image'] as String,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.eco_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
            ),
            const SizedBox(height: 5),
            Text(
              cat['title'] as String,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 5. Promotional Farmer Support Banner
  Widget _buildPromoBanner(double maxWidth) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 110),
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
                maxWidth > 380 ? 140 : 100,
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
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const FarmerProfileScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Meet Farmers',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                        ],
                      ),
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

  // 6. Most Popular / Best Sellers Section (With Real Images)
  Widget _buildPopularProductsSection() {
    if (_isLoadingProducts) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    
    if (_popularProducts.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final products = _popularProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Most Popular Produce',
                    style: GoogleFonts.poppins(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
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
                      'Real Farm Harvest',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1B5E20),
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  if (widget.onNavigateToCategories != null) {
                    widget.onNavigateToCategories!();
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CategoriesScreen()),
                    );
                  }
                },
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Product Cards Carousel / Row
        SizedBox(
          height: 185,
          child: ListenableBuilder(
            listenable: _cartManager,
            builder: (context, _) {
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final prod = products[index];
                  final id = prod['id'] as String;
                  final qty = _cartManager.getItemQuantity(id);
                  final isOutOfStock = prod['is_available'] == false ||
                      prod['status'] == 'Out of Stock' ||
                      ((prod['available_qty'] as num?)?.toDouble() ?? 10) <= 0;

                  return InkWell(
                    onTap: () {
                      final productItem = ProductItem(
                        id: id,
                        name: prod['name'] as String,
                        subCategory: 'Popular Produce',
                        price: (prod['raw_price'] as num?)?.toDouble() ??
                            double.tryParse((prod['price'] as String).replaceAll('₹', '')) ??
                            24.0,
                        unit: (prod['raw_unit'] ?? (prod['unit'] as String).replaceAll('/ ', '')).toString(),
                        harvestSource: prod['farmer'] as String,
                        imagePath: prod['image'] as String,
                        isAvailable: !isOutOfStock,
                        availableQty: (prod['available_qty'] as num?)?.toDouble() ?? 0.0,
                        status: prod['status']?.toString() ?? (isOutOfStock ? 'Out of Stock' : 'In Stock'),
                        darkstoreId: prod['darkstore_id']?.toString() ?? AuthManager.instance.darkstoreId,
                        darkstoreName: prod['darkstore_name']?.toString() ?? AuthManager.instance.darkstoreName,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailScreen(product: productItem),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 154,
                      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEDE9DF), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.025),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Real Product Image with soft badge
                          Expanded(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Center(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      prod['image'] as String,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(
                                        Icons.eco,
                                        color: AppColors.primary,
                                        size: 36,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isOutOfStock
                                          ? const Color(0xFFD32F2F)
                                          : Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      isOutOfStock ? 'Out of Stock' : 'Fresh',
                                      style: GoogleFonts.poppins(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w700,
                                        color: isOutOfStock ? Colors.white : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Name
                          Text(
                            prod['name'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),

                          // Farmer Name
                          Text(
                            isOutOfStock
                                ? 'Unavailable in ${prod['darkstore_name'] ?? "hub"}'
                                : prod['farmer'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w400,
                              color: isOutOfStock ? const Color(0xFFD32F2F) : AppColors.textMuted,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Price & Add Button Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: RichText(
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    style: GoogleFonts.poppins(
                                      color: AppColors.textDark,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    children: [
                                      TextSpan(text: prod['price'] as String),
                                      TextSpan(
                                        text: ' ${prod['unit']}',
                                        style: GoogleFonts.poppins(
                                          color: AppColors.textMuted,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),

                              // Add / Quantity Stepper OR Notify Me
                              if (isOutOfStock)
                                InkWell(
                                  onTap: () => _handleNotifyMe(prod),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _notifiedProductIds.contains(id)
                                          ? const Color(0xFFE8F5E9)
                                          : const Color(0xFFFFF3E0),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _notifiedProductIds.contains(id)
                                            ? const Color(0xFF81C784)
                                            : const Color(0xFFFFB74D),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _notifiedProductIds.contains(id)
                                              ? Icons.check_circle_rounded
                                              : Icons.notifications_active_outlined,
                                          size: 13,
                                          color: _notifiedProductIds.contains(id)
                                              ? const Color(0xFF2E7D32)
                                              : const Color(0xFFE65100),
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          _notifiedProductIds.contains(id) ? 'Notified' : 'Notify',
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: _notifiedProductIds.contains(id)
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
                                  onTap: () => _incrementProduct(id, prod),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => _decrementProduct(id),
                                        child: const Icon(Icons.remove, color: Colors.white, size: 13),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 3),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _incrementProduct(id, prod),
                                        child: const Icon(Icons.add, color: Colors.white, size: 13),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // 7. Track Your Order & Live Delivery Status (Visible on Homepage)
  Widget _buildTrackOrderSection(double maxWidth) {
    if (_activeOrder == null) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEAF5EE), Color(0xFFF3FAF5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFC8E6C9), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Live Delivery Status',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF136B3B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF4ADE80),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '5-10 MINS',
                                  style: GoogleFonts.poppins(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Active Hub: ${AuthManager.instance.darkstoreName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2EDE4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLiveBadgeItem('🌾 Direct Farm'),
                  const Icon(Icons.arrow_forward_rounded, size: 13, color: AppColors.primary),
                  _buildLiveBadgeItem('🏪 Hub Packing'),
                  const Icon(Icons.arrow_forward_rounded, size: 13, color: AppColors.primary),
                  _buildLiveBadgeItem('⚡ 5-Min Delivery'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final orderId = _activeOrder!['id']?.toString() ?? '#ORD';
    final status = (_activeOrder!['status']?.toString() ?? 'pending').toLowerCase();
    final darkstoreName = _activeOrder!['darkstore_name']?.toString() ?? AuthManager.instance.darkstoreName;
    final totalAmount = (_activeOrder!['total_amount'] as num?)?.toDouble() ?? 0.0;
    final itemsList = _activeOrder!['items'] as List<dynamic>? ?? [];

    final isConfirmed = status == 'pending' || status == 'accepted' || status == 'in_progress' || status == 'processing' || status == 'dispatched';
    final isPacking = status == 'in_progress' || status == 'processing' || status == 'dispatched';
    final isOutForDelivery = status == 'dispatched';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isTrackingExpanded ? AppColors.primary : const Color(0xFFEDE9DF),
          width: _isTrackingExpanded ? 1.6 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Top Summary Bar (Tap to toggle live track)
            InkWell(
              onTap: () {
                setState(() {
                  _isTrackingExpanded = !_isTrackingExpanded;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isTrackingExpanded ? const Color(0xFFF3F8EE) : Colors.white,
                ),
                child: Row(
                  children: [
                    // Lottie Animation
                    SizedBox(
                      width: 65,
                      height: 65,
                      child: Lottie.asset(
                        'assets/animations/delivery.json',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          decoration: const BoxDecoration(
                            color: AppColors.primaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.two_wheeler_rounded,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Order Info & Status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Track Your Order',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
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
                                  'LIVE',
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1B5E20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Order $orderId • ${status.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.bolt_rounded, size: 14, color: AppColors.accentOrange),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  isOutForDelivery ? 'Out for Delivery • Arriving Soon' : 'Packing at $darkstoreName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accentOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Expand / Collapse Icon Button
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _isTrackingExpanded ? AppColors.primary : AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isTrackingExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: _isTrackingExpanded ? Colors.white : AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Expanded Live Tracking Content directly on Home Screen
            if (_isTrackingExpanded)
              Container(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: Color(0xFFEDE9DF), height: 24),

                    // Live Delivery Animation Banner
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFBF8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5EDE0)),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            bottom: 12,
                            left: 16,
                            right: 16,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.borderLight,
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: isOutForDelivery ? 0.85 : (isPacking ? 0.5 : 0.25),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            child: SizedBox(
                              width: 130,
                              height: 85,
                              child: Lottie.asset(
                                'assets/animations/delivery.json',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.delivery_dining_rounded,
                                  color: AppColors.primary,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 24,
                            child: Container(
                              constraints: BoxConstraints(maxWidth: maxWidth - 60),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isOutForDelivery ? 'Rider is on the way' : 'Packing in $darkstoreName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Order Progress Steps
                    Text(
                      'Live Delivery Timeline',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildTrackingStep(
                      title: 'Order Placed & Confirmed',
                      time: 'Live',
                      subtitle: 'Directly linked to $darkstoreName',
                      isCompleted: isConfirmed,
                      isCurrent: !isPacking,
                    ),
                    _buildTrackingStep(
                      title: 'Sanitized Packing at Hub',
                      time: '5-10 Min Slot',
                      subtitle: 'Packed from $darkstoreName live inventory',
                      isCompleted: isPacking,
                      isCurrent: isPacking && !isOutForDelivery,
                    ),
                    _buildTrackingStep(
                      title: 'Out for Express Delivery',
                      time: 'Fast Delivery',
                      subtitle: 'Local Rider assigned',
                      isCompleted: isOutForDelivery,
                      isCurrent: isOutForDelivery,
                      isLast: true,
                    ),

                    const SizedBox(height: 16),

                    // Rider Call & View Details Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DeliveryTrackingScreen(
                                    orderId: orderId,
                                    orderDate: 'Today',
                                    totalAmount: totalAmount,
                                    totalItems: itemsList.length,
                                    items: itemsList,
                                    deliveryAddress: _activeOrder!['notes'] ?? AuthManager.instance.userAddress,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.receipt_long_rounded, size: 16, color: Colors.white),
                            label: Text(
                              'View Order Details',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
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
    );
  }

  Widget _buildTrackingStep({
    required String title,
    required String time,
    required String subtitle,
    required bool isCompleted,
    required bool isCurrent,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.primary
                    : isCurrent
                        ? AppColors.accentOrange
                        : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted
                    ? Icons.check
                    : isCurrent
                        ? Icons.pedal_bike_rounded
                        : Icons.circle,
                color: Colors.white,
                size: 12,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isCompleted ? AppColors.primary : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                        color: isCurrent ? AppColors.textDark : AppColors.textMedium,
                      ),
                    ),
                    Text(
                      time,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isCurrent ? AppColors.accentOrange : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 8. Trust & Value Proposition Badges
  Widget _buildTrustBadges() {
    final badges = [
      {
        'icon': Icons.eco_outlined,
        'title': 'Pure & Fresh',
        'subtitle': 'Directly from farm to doorstep',
      },
      {
        'icon': Icons.currency_rupee_rounded,
        'title': 'Fair Pricing',
        'subtitle': 'No middleman commissions',
      },
      {
        'icon': Icons.diversity_3_outlined,
        'title': 'Farmer Support',
        'subtitle': 'Empowering Indian growers',
      },
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7EE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E8CD), width: 1),
      ),
      child: Row(
        children: badges.map((b) {
          return Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    b['icon'] as IconData,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b['title'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        b['subtitle'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 8.5,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLiveBadgeItem(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF136B3B),
      ),
    );
  }
}
