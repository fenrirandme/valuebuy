import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/pages/cart/cart_page.dart';
import 'package:valuebuyin/pages/product_detail_page.dart' as productDetail;
import 'package:valuebuyin/widgets/product_card.dart';
import 'package:valuebuyin/services/performance_service.dart';
import 'dart:async';

class ProductGridScreen extends StatefulWidget {
  const ProductGridScreen({super.key});

  @override
  State<ProductGridScreen> createState() => _ProductGridScreenState();
}

class _ProductGridScreenState extends State<ProductGridScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  final PerformanceService _performanceService = Get.find<PerformanceService>();

  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _errorMessage = '';
  String _searchQuery = '';

  // Advanced caching
  static final Map<String, List<Map<String, dynamic>>> _categoryCache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheDuration = Duration(minutes: 10);

  // Performance optimization
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounceTimer;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializePerformance();
    _loadProducts();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
    _scaleController.forward();
  }

  void _initializePerformance() {
    // Preload critical images
    _preloadImages();

    // Setup scroll optimization
    _scrollController.addListener(_onScroll);

    // Setup search debouncing
    _searchController.addListener(_onSearchChanged);
  }

  void _preloadImages() {
    // Preload common product images
    final commonImages = [
      'https://example.com/flour.jpg',
      'https://example.com/oil.jpg',
      'https://example.com/salt.jpg',
    ];

    _performanceService.preloadImages(commonImages, priority: 2);
  }

  void _onScroll() {
    // Implement infinite scroll or lazy loading if needed
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more products if needed
    }
  }

  void _onSearchChanged() {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
        _isSearching = true;
      });
      _filterProducts();
    });
  }

  void _filterProducts() {
    if (_searchQuery.isEmpty) {
      setState(() {
        _isSearching = false;
      });
      return;
    }

    // Filter products based on search query
    final filteredProducts =
        _products.where((product) {
          final name = product['product_name']?.toString().toLowerCase() ?? '';
          final category = product['category']?.toString().toLowerCase() ?? '';
          return name.contains(_searchQuery) || category.contains(_searchQuery);
        }).toList();

    setState(() {
      _products = filteredProducts;
      _isSearching = false;
    });
  }

  Future<void> _loadProducts() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      // Check cache first
      final cachedProducts = _getCachedProducts();
      if (cachedProducts.isNotEmpty) {
        setState(() {
          _products = cachedProducts;
          _isLoading = false;
        });
        return;
      }

      // Fetch from API with caching
      final products = await _performanceService.cachedApiCall(
        'all_products_grid',
        () => _fetchProductsFromAPI(),
        priority: 1,
      );

      // Cache the results
      _cacheProducts(products);

      setState(() {
        _products = products;
        _isLoading = false;
      });

      // Preload product images
      _preloadProductImages(products);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
      debugPrint('Error loading products: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _fetchProductsFromAPI() async {
    final response = await Supabase.instance.client
        .from('products')
        .select(
          'product_name, weight, price_0_5, price_6_25, price_26_50, price_51_100, price_100_above, image_url, description, category',
        )
        .limit(100); // Limit for performance

    return List<Map<String, dynamic>>.from(response);
  }

  void _cacheProducts(List<Map<String, dynamic>> products) {
    _categoryCache['all_products'] = products;
    _cacheTimestamps['all_products'] = DateTime.now();
  }

  List<Map<String, dynamic>> _getCachedProducts() {
    final timestamp = _cacheTimestamps['all_products'];
    if (timestamp != null &&
        DateTime.now().difference(timestamp) <= _cacheDuration) {
      return _categoryCache['all_products'] ?? [];
    }
    return [];
  }

  void _preloadProductImages(List<Map<String, dynamic>> products) {
    final imageUrls =
        products
            .map((product) => product['image_url']?.toString() ?? '')
            .where((url) => url.isNotEmpty)
            .take(20) // Limit to first 20 images
            .toList();

    _performanceService.preloadImages(imageUrls, priority: 1);
  }

  Future<void> _refreshProducts() async {
    setState(() {
      _isRefreshing = true;
    });

    // Clear cache and reload
    _categoryCache.clear();
    _cacheTimestamps.clear();

    await _loadProducts();

    setState(() {
      _isRefreshing = false;
    });
  }

  void _navigateToProductDetail(Map<String, dynamic> product, int index) {
    final weight = double.tryParse(product['weight']?.toString() ?? '0') ?? 0.0;
    final price = _getPriceForWeight(product, weight);

    Get.toNamed(
      '/product_detail',
      arguments: {
        'image': product['image_url'] ?? '',
        'name': product['product_name'] ?? 'Unknown',
        'weight': product['weight'] ?? '0',
        'price': price,
        'category': product['category'] ?? 'Unknown',
        'description': product['description'] ?? 'No description available',
        'products': _products.isNotEmpty ? _products : [],
        'currentIndex': index,
        'parentIndex': index,
      },
    );
  }

  double _getPriceForWeight(Map<String, dynamic> product, double weight) {
    if (weight <= 5) {
      return product['price_0_5'] ?? 0.0;
    } else if (weight <= 25) {
      return product['price_6_25'] ?? 0.0;
    } else if (weight <= 50) {
      return product['price_26_50'] ?? 0.0;
    } else if (weight <= 100) {
      return product['price_51_100'] ?? 0.0;
    } else {
      return product['price_100_above'] ?? 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final CartController cartController = Get.find<CartController>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(screenWidth),
        body: RefreshIndicator(
          onRefresh: _refreshProducts,
          color: Colors.orangeAccent[700],
          child: _buildBody(screenWidth, screenHeight),
        ),
        bottomNavigationBar: NavigationMenu(currentIndex: 1, onTap: (index) {}),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double screenWidth) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 2,
      title: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Text(
            'All Products',
            style: TextStyle(
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ),
      actions: [_buildSearchIcon(screenWidth), _buildCartIcon(screenWidth)],
      bottom: _buildSearchBar(screenWidth),
    );
  }

  Widget _buildSearchIcon(double screenWidth) {
    return IconButton(
      icon: Icon(
        Icons.search,
        size: screenWidth * 0.06,
        color: Colors.orangeAccent[700],
      ),
      onPressed: () {
        // Focus search field
        FocusScope.of(context).requestFocus(FocusNode());
        Future.delayed(const Duration(milliseconds: 100), () {
          FocusScope.of(context).requestFocus(FocusNode());
        });
      },
    );
  }

  Widget _buildCartIcon(double screenWidth) {
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.02),
      child: Stack(
        children: [
          IconButton(
            icon: Icon(
              Icons.shopping_cart,
              size: screenWidth * 0.06,
              color: Colors.orangeAccent[700],
            ),
            onPressed: () => Get.toNamed('/cart'),
          ),
          // Cart badge would go here
        ],
      ),
    );
  }

  PreferredSize _buildSearchBar(double screenWidth) {
    return PreferredSize(
      preferredSize: Size.fromHeight(screenWidth * 0.15),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: Icon(
                Icons.search,
                size: screenWidth * 0.05,
                color: Colors.grey[600],
              ),
              suffixIcon:
                  _searchQuery.isNotEmpty
                      ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          size: screenWidth * 0.05,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                          _loadProducts(); // Reload original products
                        },
                      )
                      : null,
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.025),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.03,
              ),
            ),
            style: TextStyle(fontSize: screenWidth * 0.04),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(double screenWidth, double screenHeight) {
    if (_isLoading) {
      return _buildLoadingState(screenWidth, screenHeight);
    }

    if (_errorMessage.isNotEmpty) {
      return _buildErrorState(screenWidth, screenHeight);
    }

    if (_products.isEmpty) {
      return _buildEmptyState(screenWidth, screenHeight);
    }

    return _buildProductGrid(screenWidth, screenHeight);
  }

  Widget _buildLoadingState(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: screenWidth * 0.15,
            height: screenWidth * 0.15,
            child: CircularProgressIndicator(
              strokeWidth: screenWidth * 0.01,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.orangeAccent[700]!,
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.03),
          Text(
            'Loading Products...',
            style: TextStyle(
              fontSize: screenWidth * 0.045,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: screenWidth * 0.15,
            color: Colors.red[300],
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: screenWidth * 0.05,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            _errorMessage,
            style: TextStyle(
              fontSize: screenWidth * 0.035,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.03),
          ElevatedButton.icon(
            onPressed: _loadProducts,
            icon: Icon(Icons.refresh, size: screenWidth * 0.04),
            label: Text(
              'Try Again',
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent[700],
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.06,
                vertical: screenHeight * 0.015,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.025),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: screenWidth * 0.15,
            color: Colors.grey[400],
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            _searchQuery.isNotEmpty
                ? 'No products found'
                : 'No Products Available',
            style: TextStyle(
              fontSize: screenWidth * 0.05,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try adjusting your search terms'
                : 'Check back later for new products',
            style: TextStyle(
              fontSize: screenWidth * 0.035,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(double screenWidth, double screenHeight) {
    final crossAxisCount = (screenWidth / 180).floor();
    final itemCount = _products.length;

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(screenWidth * 0.04),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount < 2 ? 2 : crossAxisCount,
        crossAxisSpacing: screenWidth * 0.04,
        mainAxisSpacing: screenWidth * 0.04,
        childAspectRatio: 0.73,
      ),
      itemCount: itemCount,
      cacheExtent: 1000, // Optimize scrolling performance
      itemBuilder: (context, index) {
        final product = _products[index];
        return _buildProductCard(product, index, screenWidth);
      },
    );
  }

  Widget _buildProductCard(
    Map<String, dynamic> product,
    int index,
    double screenWidth,
  ) {
    return Hero(
      tag: 'product_${product['product_name'] ?? 'unknown'}_$index',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToProductDetail(product, index),
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 14,
                  spreadRadius: 2,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(screenWidth * 0.03)),
                  child: Image.network(
                    product['image_url'] ?? '',
                    height: screenWidth * 0.32,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: screenWidth * 0.32,
                      color: Colors.grey[200],
                      child: Icon(Icons.broken_image, size: screenWidth * 0.12, color: Colors.grey[400]),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['product_name'] ?? 'Unknown',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: screenWidth * 0.045, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: screenWidth * 0.012),
                      Text(
                        product['category'] ?? '',
                        style: TextStyle(fontSize: screenWidth * 0.032, color: Colors.orangeAccent[700], fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: screenWidth * 0.012),
                      Text(
                        'Weight: ${product['weight']?.toString() ?? ''}',
                        style: TextStyle(fontSize: screenWidth * 0.032, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }
}
