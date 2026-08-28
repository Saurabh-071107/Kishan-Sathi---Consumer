import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:consumer_app/main.dart';
import 'package:consumer_app/core/state/auth_manager.dart';
import 'package:consumer_app/core/state/cart_manager.dart';
import 'package:consumer_app/screens/address/select_address_screen.dart';
import 'package:consumer_app/screens/address/select_delivery_slot_screen.dart';
import 'package:consumer_app/screens/cart/cart_screen.dart';
import 'package:consumer_app/screens/categories/categories_screen.dart';
import 'package:consumer_app/screens/categories/category_product_list_screen.dart';
import 'package:consumer_app/screens/farmers/farmer_profile_screen.dart';
import 'package:consumer_app/screens/home/home_screen.dart';
import 'package:consumer_app/screens/navigation/main_navigation_screen.dart';
import 'package:consumer_app/screens/orders/delivery_tracking_screen.dart';
import 'package:consumer_app/screens/payment/payment_screen.dart';
import 'package:consumer_app/screens/products/product_detail_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthManager.instance.logout();
  });

  testWidgets('Welcome screen renders buttons and navigation smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KisanSathiConsumerApp());

    // Verify presence of Login and Register action buttons
    expect(find.text('Sign In / Login'), findsOneWidget);
    expect(find.text('Create New Account'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('Home screen renders English hero greeting, categories, and best sellers', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );

    // Verify quick commerce top bar
    expect(find.text('Kisan in!'), findsOneWidget);
    expect(find.text('Deliver in 5 min'), findsOneWidget);

    // Verify presence of English greeting and produce categories
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Grains'), findsOneWidget);
    expect(find.text('Pulses'), findsOneWidget);
    expect(find.text('Spices'), findsOneWidget);
    expect(find.text('Dairy & Milk'), findsOneWidget);
    expect(find.text('Oils'), findsOneWidget);
    expect(find.text('Millets'), findsOneWidget);
    expect(find.text('Organic'), findsOneWidget);
    expect(find.text('View All'), findsWidgets);

    // Verify Support Local Farmers promotional banner in English
    expect(find.text('Support Local Farmers, Build a Stronger India'), findsOneWidget);

    // Verify Most Popular section in English
    expect(find.text('Most Popular Produce'), findsOneWidget);
    expect(find.text('Farm Fresh Tomato'), findsOneWidget);
  });

  testWidgets('MainNavigationScreen hosts bottom navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('Categories screen renders English grid items and farmer banner', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CategoriesScreen(),
      ),
    );

    // Verify presence of AppBar title in English
    expect(find.text('Categories'), findsOneWidget);

    // Verify presence of core categories in English
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Food Grains'), findsOneWidget);
    expect(find.text('Pulses & Lentils'), findsOneWidget);

    // Scroll down to reveal bottom elements in CustomScrollView
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    // Verify presence of Farmer banner text
    expect(find.text('Support Local Farmers, Build a Stronger India'), findsOneWidget);
  });

  testWidgets('CategoryProductListScreen renders product items and subcategories', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CategoryProductListScreen(
          categoryId: 'vegetables',
          categoryTitle: 'Vegetables',
        ),
      ),
    );

    // Verify title and subcategory chips
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Fruiting'), findsOneWidget);

    // Verify produce items in list
    expect(find.text('Tomato (Desi)'), findsOneWidget);
    expect(find.text('Potato (Desi)'), findsOneWidget);
    expect(find.text('Onion (Desi)'), findsOneWidget);
  });

  testWidgets('ProductDetailScreen renders hero produce info, farmer card, pack sizes, and Add to Cart in English', (WidgetTester tester) async {
    const testProduct = ProductItem(
      id: 'v_tomato',
      name: 'Tomato (Desi)',
      subCategory: 'Fruiting',
      price: 24.0,
      unit: 'kg',
      harvestSource: 'Fresh from Farm',
      imagePath: 'assets/images/products/tomato.jpg',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ProductDetailScreen(product: testProduct),
      ),
    );

    // Verify English titles and tags
    expect(find.text('Tomato (Desi)'), findsOneWidget);
    expect(find.text('Chemical Free'), findsOneWidget);
    expect(find.text('Product Description'), findsOneWidget);
    expect(find.text('Grown by Farmer'), findsOneWidget);
    expect(find.text('Ramlal Yadav'), findsOneWidget);
    expect(find.text('Available Quantity'), findsOneWidget);
    expect(find.text('1 kg'), findsWidgets);
    expect(find.text('Add to Cart'), findsOneWidget);
  });

  testWidgets('CartScreen renders items list, bill breakdown, and checkout action in English', (WidgetTester tester) async {
    CartManager.instance.clearCart();
    CartManager.instance.addItem(
      id: 'v_tomato',
      name: 'Tomato (Desi)',
      packSize: '1 kg',
      unitPrice: 28.0,
      imagePath: 'assets/images/products/tomato.jpg',
      weightPerUnit: '1 kg',
      quantity: 1,
    );
    CartManager.instance.addItem(
      id: 'v_potato',
      name: 'Potato (Desi)',
      packSize: '1 kg',
      unitPrice: 22.0,
      imagePath: 'assets/images/products/potato.jpg',
      weightPerUnit: '1 kg',
      quantity: 1,
    );
    CartManager.instance.addItem(
      id: 'v_onion',
      name: 'Onion (Desi)',
      packSize: '1 kg',
      unitPrice: 30.0,
      imagePath: 'assets/images/products/onion.jpg',
      weightPerUnit: '1 kg',
      quantity: 1,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: CartScreen(),
      ),
    );

    // Verify header and items
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Tomato (Desi)'), findsOneWidget);
    expect(find.text('Potato (Desi)'), findsOneWidget);
    expect(find.text('Onion (Desi)'), findsOneWidget);

    // Verify bill breakdown
    expect(find.text('Bill Details'), findsOneWidget);
    expect(find.text('Total Items'), findsOneWidget);
    expect(find.text('Items Subtotal'), findsOneWidget);
    expect(find.text('Grand Total'), findsOneWidget);

    // Verify checkout action is present and reachable
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Proceed to Checkout'), findsOneWidget);
  });

  testWidgets('CartScreen renders empty cart view with recommendations and explore action when cart is empty', (WidgetTester tester) async {
    CartManager.instance.clearCart();

    await tester.pumpWidget(
      const MaterialApp(
        home: CartScreen(),
      ),
    );

    expect(find.text('Your Basket is Empty'), findsOneWidget);
    expect(find.text('Recommended for You'), findsOneWidget);
    expect(find.text('Browse All Categories'), findsOneWidget);
    expect(find.text('Tomato (Desi)'), findsOneWidget);
  });

  testWidgets('SelectAddressScreen renders address cards, radio selector, and Deliver button in English', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SelectAddressScreen(),
      ),
    );

    // Verify header
    expect(find.text('Delivery Address'), findsOneWidget);

    // Verify Home and Office addresses
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Office'), findsOneWidget);
    expect(find.text('Amit Sharma'), findsNWidgets(2));
    expect(find.text('101, Green Vihar Society, Viman Nagar, Pune - 411014'), findsOneWidget);

    // Verify actions
    expect(find.text('Add New Address'), findsOneWidget);
    expect(find.text('Deliver to this Address'), findsOneWidget);
  });

  testWidgets('SelectDeliverySlotScreen renders date selector, time slots, and Confirm Slot button in English', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SelectDeliverySlotScreen(),
      ),
    );

    // Verify header
    expect(find.text('Select Delivery Slot'), findsOneWidget);

    // Verify date tabs
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Tuesday'), findsOneWidget);
    expect(find.text('Wednesday'), findsOneWidget);

    // Verify time slots
    expect(find.text('⚡ Express Delivery in 5 min'), findsOneWidget);
    expect(find.text('Morning 7:00 AM - 9:00 AM'), findsOneWidget);
    expect(find.text('Morning 9:00 AM - 11:00 AM'), findsOneWidget);

    // Verify action
    expect(find.text('Confirm Slot'), findsOneWidget);
  });

  testWidgets('PaymentScreen renders UPI, cards, net banking, total amount and Make Payment button in English', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PaymentScreen(totalAmount: 100.0),
      ),
    );

    // Verify header and section title
    expect(find.text('Choose Payment Method'), findsOneWidget);

    // Verify payment methods in English
    expect(find.text('UPI'), findsWidgets);
    expect(find.text('Debit / Credit Card'), findsOneWidget);
    expect(find.text('Net Banking'), findsOneWidget);
    expect(find.text('Wallets (Paytm / PhonePe)'), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);

    // Verify bottom total and button
    expect(find.text('Total Payable'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget);
    expect(find.text('Make Payment'), findsNWidgets(2));
  });

  testWidgets('DeliveryTrackingScreen renders order details, stepper, expected delivery and view details button in English', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DeliveryTrackingScreen(),
      ),
    );

    // Verify header
    expect(find.text('My Order'), findsOneWidget);

    // Verify order ID and confirmation status
    expect(find.text('Order #ORD20240518001'), findsOneWidget);
    expect(find.text('Order Confirmed'), findsOneWidget);
    expect(find.text('We are packing your fresh farm harvest'), findsOneWidget);

    // Verify stepper labels
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Processing'), findsOneWidget);

    // Verify expected delivery and amount
    expect(find.text('Expected Delivery'), findsOneWidget);
    expect(find.text('19 May 2024, Morning 9 AM - 11 AM'), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget);

    // Verify bottom actions
    expect(find.text('Order Details'), findsOneWidget);
    expect(find.text('Back to Home'), findsOneWidget);
  });

  testWidgets('FarmerProfileScreen renders farmer portrait, rating, bio, and View Products button in English', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FarmerProfileScreen(),
      ),
    );

    // Verify header
    expect(find.text('Our Farmers'), findsOneWidget);

    // Verify farmer profile details
    expect(find.text('Ramlal Yadav'), findsOneWidget);
    expect(find.text('Village: Khed, Pune, Maharashtra'), findsOneWidget);
    expect(find.text('4.8 (266 Ratings)'), findsOneWidget);

    // Verify bottom action
    expect(find.text("View Farmer's Products"), findsOneWidget);
  });

  testWidgets('App keeps user logged in and opens MainNavigationScreen when session exists', (WidgetTester tester) async {
    await AuthManager.instance.login(
      phone: '9876543210',
      name: 'Saurabh Kulkarni',
      email: 'saurabh@kisansathi.in',
      address: '101, Green Vihar, Pune',
    );

    expect(AuthManager.instance.isLoggedIn, isTrue);

    await tester.pumpWidget(const KisanSathiConsumerApp());
    await tester.pumpAndSettle();

    // Verify app opens directly to MainNavigationScreen (Home tab) rather than WelcomeScreen
    expect(find.text('Kisan in!'), findsOneWidget);
    expect(find.text('Sign In / Login'), findsNothing);
  });
}
