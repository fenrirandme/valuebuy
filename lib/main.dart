import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/pages/adress/edit_address_page.dart';
import 'package:valuebuyin/pages/adress/saved_address_page.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/controllers/address_controller.dart';
import 'package:valuebuyin/controllers/order_controller.dart' as controllers;
import 'package:valuebuyin/pages/cart/cart_page.dart';
import 'package:valuebuyin/pages/product_grid_screen.dart';
import 'package:valuebuyin/login%20credentials/login_page.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/widgets/category_list.dart';
import 'package:valuebuyin/pages/profile_page.dart';
import 'package:valuebuyin/services/performance_service.dart';
import 'package:valuebuyin/services/database_test_service.dart';
import 'package:valuebuyin/services/auth_service.dart';
import 'package:valuebuyin/splash_screen.dart';
import 'package:valuebuyin/pages/product_detail_page.dart';
import 'package:valuebuyin/pages/adress/address_page.dart';
import 'package:valuebuyin/pages/checkout_page.dart';
import 'package:valuebuyin/pages/order_tracking_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations for better performance
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Supabase with error handling
  try {
    await Supabase.initialize(
      url: 'https://xfgrxmbysmngnwkzipkq.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhmZ3J4bWJ5c21uZ253a3ppcGtxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzkzNjc0MzgsImV4cCI6MjA1NDk0MzQzOH0.y72dz0mzcvEwyatpMZ4TVwDp2wZaydYRg4lDVu166fk',
    );
  } catch (e) {
    debugPrint('Supabase initialization error: $e');
  }

  // Initialize performance service first
  Get.put(PerformanceService());

  // Initialize auth service for persistent login
  Get.put(AuthService());

  // Test database connection
  try {
    final dbTestService = DatabaseTestService();
    await dbTestService.testDatabaseConnection();
    debugPrint('Database connection test passed');
  } catch (e) {
    debugPrint('Database connection test failed: $e');
  }

  // Initialize controllers with lazy loading
  Get.lazyPut(() => CartController(), fenix: true);
  Get.lazyPut(() => AddressController(), fenix: true);
  Get.lazyPut(() => controllers.OrderController(), fenix: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ValueBuyIn',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Colors.white,
        // Performance optimizations
        useMaterial3: true,
        fontFamily: 'Roboto',
        // Optimize text rendering
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16),
          bodyMedium: TextStyle(fontSize: 14),
          bodySmall: TextStyle(fontSize: 12),
        ),
      ),
      debugShowCheckedModeBanner: false,
      // Performance optimizations
      showPerformanceOverlay: false,
      showSemanticsDebugger: false,
      initialRoute: '/',
      getPages: _getPages(),
      // Optimize navigation
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    );
  }

  List<GetPage> _getPages() {
    return [
      GetPage(name: '/', page: () => const SplashScreen()),
      GetPage(
        name: '/store',
        page: () => const ProductGridScreen(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/product_detail',
        page:
            () => ProductDetailPage(
              image: Get.arguments['image'] ?? '',
              name: Get.arguments['name'] ?? '',
              weight: Get.arguments['weight'] ?? '',
              price: Get.arguments['price'] ?? 0.0,
              description: Get.arguments['description'] ?? '',
              category: Get.arguments['category'] ?? '',
              products: Get.arguments['products'] ?? [],
              currentIndex: Get.arguments['currentIndex'] ?? 0,
              parentIndex: Get.arguments['parentIndex'] ?? 0,
            ),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/cart',
        page: () => CartPage(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/profile',
        page:
            () => ProfilePage(
              uid: Supabase.instance.client.auth.currentUser?.id ?? '',
            ),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/saved_addresses',
        page: () => const SavedAddressPage(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/add_address',
        page: () => const AddressPage(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/edit_address',
        page:
            () => EditAddressPage(
              address: Get.arguments['address'],
              index: Get.arguments['index'] ?? 0,
            ),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/checkout',
        page:
            () => CheckoutPage(
              cartItems: Get.arguments['cartItems'] ?? {},
              subtotal: Get.arguments['subtotal'] ?? 0.0,
            ),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/login',
        page: () => const LoginPage(),
        transition: Transition.fadeIn,
      ),
      GetPage(
        name: '/order_tracking',
        page: () => OrderTrackingPage(order: Get.arguments['order'] ?? {}),
        transition: Transition.fadeIn,
      ),
    ];
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // Cache categories to avoid rebuilding
  static const List<String> categories = ['Flour', 'Oil', 'Salt & Sugar'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(150),
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.black, fontSize: 24),
          textAlign: TextAlign.center,
        ),
        actions: [_buildCartIcon()],
        bottom: _buildTabBar(),
      ),
    );
  }

  Widget _buildCartIcon() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(
        children: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart,
              color: Color.fromARGB(255, 150, 97, 0),
            ),
            onPressed: _onCartPressed,
          ),
          _buildCartBadge(),
        ],
      ),
    );
  }

  Widget _buildCartBadge() {
    return Obx(() {
      final cartController = Get.find<CartController>();
      final itemCount = cartController.getTotalItemCount();
      return itemCount > 0
          ? Positioned(
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$itemCount',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          )
          : const SizedBox.shrink();
    });
  }

  PreferredSize _buildTabBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.orangeAccent[700],
            labelColor: Colors.orangeAccent[700],
            unselectedLabelColor: Colors.grey,
            tabs: categories.map((category) => Tab(text: category)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return TabBarView(
      controller: _tabController,
      children:
          categories
              .map((category) => CategoryList(category: category))
              .toList(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return NavigationMenu(
      currentIndex: 0,
      onTap: (index) {
        debugPrint('Navigated to index: $index');
      },
    );
  }

  void _onCartPressed() async {
    try {
      final cartController = Get.find<CartController>();
      await cartController.fetchCartItems();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CartPage()),
      );
    } catch (e) {
      debugPrint('Cart navigation error: $e');
    }
  }
}
