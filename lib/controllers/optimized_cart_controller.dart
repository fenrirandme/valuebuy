import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/services/performance_service.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class OptimizedCartController extends GetxController {
  final RxMap<String, List<Map<String, dynamic>>> cartItems =
      <String, List<Map<String, dynamic>>>{}.obs;
  final RxInt cartItemCount = 0.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxDouble cartTotal = 0.0.obs;
  final RxBool isRefreshing = false.obs;

  final supabase = Supabase.instance.client;
  late PerformanceService _performanceService;

  // Advanced caching
  static final Map<String, dynamic> _productCache = {};
  static final Map<String, DateTime> _productCacheTimestamps = {};
  static const Duration _productCacheDuration = Duration(minutes: 15);

  // Performance optimization
  bool _isInitialized = false;
  Timer? _autoSaveTimer;
  Timer? _cacheCleanupTimer;

  @override
  void onInit() {
    super.onInit();
    _performanceService = Get.find<PerformanceService>();
    _initializeAdvancedCart();
    _startAutoSave();
    _startCacheCleanup();
  }

  void _initializeAdvancedCart() async {
    try {
      await _loadCachedCartData();
      await _preloadProductData();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Cart initialization error: $e');
    }
  }

  void _startAutoSave() {
    _autoSaveTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
      if (_isInitialized) {
        _saveCartState();
      }
    });
  }

  void _startCacheCleanup() {
    _cacheCleanupTimer = Timer.periodic(const Duration(minutes: 10), (timer) {
      _cleanupProductCache();
    });
  }

  /// Load cached cart data with advanced error handling
  Future<void> _loadCachedCartData() async {
    try {
      final cachedCount = await _performanceService.loadFromLocalStorage<int>(
        'cart_item_count',
      );
      final cachedTotal = await _performanceService
          .loadFromLocalStorage<double>('cart_total');

      if (cachedCount != null) {
        cartItemCount.value = cachedCount;
      }
      if (cachedTotal != null) {
        cartTotal.value = cachedTotal;
      }
    } catch (e) {
      debugPrint('Error loading cached cart data: $e');
    }
  }

  /// Preload product data for faster operations
  Future<void> _preloadProductData() async {
    try {
      final products = await _performanceService.cachedApiCall(
        'all_products_cache',
        () => supabase
            .from('products')
            .select(
              'product_name, price_0_5, price_6_25, price_26_50, price_51_100, price_100_above',
            ),
        priority: 2,
      );

      for (final product in products) {
        _productCache[product['product_name']] = product;
        _productCacheTimestamps[product['product_name']] = DateTime.now();
      }
    } catch (e) {
      debugPrint('Error preloading product data: $e');
    }
  }

  /// Cleanup expired product cache
  void _cleanupProductCache() {
    final now = DateTime.now();
    final keysToRemove = <String>[];

    for (final entry in _productCacheTimestamps.entries) {
      if (now.difference(entry.value) > _productCacheDuration) {
        keysToRemove.add(entry.key);
      }
    }

    for (final key in keysToRemove) {
      _productCache.remove(key);
      _productCacheTimestamps.remove(key);
    }

    if (keysToRemove.isNotEmpty) {
      debugPrint(
        'Cleaned up ${keysToRemove.length} expired product cache entries',
      );
    }
  }

  /// Save cart state to local storage
  Future<void> _saveCartState() async {
    try {
      await _performanceService.saveToLocalStorage(
        'cart_item_count',
        cartItemCount.value,
      );
      await _performanceService.saveToLocalStorage(
        'cart_total',
        cartTotal.value,
      );
    } catch (e) {
      debugPrint('Error saving cart state: $e');
    }
  }

  /// Ultra-fast add to cart with intelligent caching
  Future<void> addToCart(Map<String, dynamic> product, double weight) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User is not logged in.');
      }

      // Validate product data
      if (product['name'] == null || product['name'].toString().isEmpty) {
        throw Exception('Product name is missing.');
      }

      // Get product price from cache or API
      final productData = await _getProductData(product['name']);
      if (productData == null) {
        throw Exception('Product price details not found.');
      }

      final double pricePerKg = _calculatePricePerKg(productData, weight);
      final double totalPrice = pricePerKg * weight;

      // Check if product already exists in cart
      final existingItem = await _getExistingCartItem(userId, product['name']);

      if (existingItem != null) {
        // Update existing item
        await _updateExistingCartItem(
          userId,
          product['name'],
          weight,
          totalPrice,
        );
        _showSuccessSnackbar(
          'Updated Cart',
          '${product['name']} weight updated in your cart!',
        );
      } else {
        // Add new item
        await _addNewCartItem(userId, product, weight, totalPrice);
        _showSuccessSnackbar(
          'Added to Cart',
          '${product['name']} has been added to your cart!',
        );
      }

      // Update cart count and cache
      await _updateCartCount();
      _updateCartTotal();
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('Error adding to cart: $e');
      _showErrorSnackbar('Error', 'Failed to add item to cart');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get product data from cache or API
  Future<Map<String, dynamic>?> _getProductData(String productName) async {
    // Check cache first
    if (_productCache.containsKey(productName)) {
      final timestamp = _productCacheTimestamps[productName];
      if (timestamp != null &&
          DateTime.now().difference(timestamp) <= _productCacheDuration) {
        return _productCache[productName];
      }
    }

    // Fetch from API with caching
    try {
      final productData = await _performanceService.cachedApiCall(
        'product_$productName',
        () =>
            supabase
                .from('products')
                .select(
                  'price_0_5, price_6_25, price_26_50, price_51_100, price_100_above',
                )
                .eq('product_name', productName)
                .maybeSingle(),
        priority: 1,
      );

      if (productData != null) {
        _productCache[productName] = productData;
        _productCacheTimestamps[productName] = DateTime.now();
      }

      return productData;
    } catch (e) {
      debugPrint('Error fetching product data: $e');
      return null;
    }
  }

  double _calculatePricePerKg(Map<String, dynamic> productData, double weight) {
    if (weight <= 5) {
      return productData['price_0_5'] ?? 0.0;
    } else if (weight <= 25) {
      return productData['price_6_25'] ?? 0.0;
    } else if (weight <= 50) {
      return productData['price_26_50'] ?? 0.0;
    } else if (weight <= 100) {
      return productData['price_51_100'] ?? 0.0;
    } else {
      return productData['price_100_above'] ?? 0.0;
    }
  }

  Future<Map<String, dynamic>?> _getExistingCartItem(
    String userId,
    String productName,
  ) async {
    try {
      final response =
          await supabase
              .from('carts')
              .select('cart_item_id, weight, price')
              .eq('user_id', userId)
              .eq('product_name', productName)
              .maybeSingle();

      return response;
    } catch (e) {
      debugPrint('Error checking existing cart item: $e');
      return null;
    }
  }

  Future<void> _updateExistingCartItem(
    String userId,
    String productName,
    double weight,
    double totalPrice,
  ) async {
    await supabase
        .from('carts')
        .update({
          'weight': weight,
          'price': totalPrice,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('user_id', userId)
        .eq('product_name', productName);
  }

  Future<void> _addNewCartItem(
    String userId,
    Map<String, dynamic> product,
    double weight,
    double totalPrice,
  ) async {
    await supabase.from('carts').insert({
      'user_id': userId,
      'product_name': product['name'],
      'weight': weight,
      'price': totalPrice,
      'category': product['category'] ?? 'Uncategorized',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Update cart count with optimization
  Future<void> _updateCartCount() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final count = await supabase
          .from('carts')
          .select('cart_item_id')
          .eq('user_id', userId);

      cartItemCount.value = count.length;
      await _performanceService.saveToLocalStorage(
        'cart_item_count',
        cartItemCount.value,
      );
    } catch (e) {
      debugPrint('Error updating cart count: $e');
    }
  }

  /// Update cart total with optimization
  void _updateCartTotal() {
    double total = 0.0;
    for (final category in cartItems.values) {
      for (final item in category) {
        total += double.tryParse(item['total_price'].toString()) ?? 0.0;
      }
    }
    cartTotal.value = total;
    _performanceService.saveToLocalStorage('cart_total', cartTotal.value);
  }

  /// Ultra-fast remove from cart
  Future<void> removeFromCart(
    String category,
    Map<String, dynamic> product,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not logged in');
      }

      await supabase.from('carts').delete().match({
        'user_id': userId,
        'product_name': product['name'],
      });

      // Update local cart items
      if (cartItems.containsKey(category)) {
        cartItems[category]!.removeWhere(
          (item) => item['name'] == product['name'],
        );
        if (cartItems[category]!.isEmpty) {
          cartItems.remove(category);
        }
        cartItems.refresh();
      }

      // Update cart count and total
      await _updateCartCount();
      _updateCartTotal();

      _showSuccessSnackbar('Removed', '${product['name']} removed from cart');
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('Error removing from cart: $e');
      _showErrorSnackbar('Error', 'Failed to remove item from cart');
    } finally {
      isLoading.value = false;
    }
  }

  /// Ultra-fast fetch cart items with advanced caching
  Future<void> fetchCartItems() async {
    try {
      isRefreshing.value = true;
      errorMessage.value = '';

      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User is not logged in.');
      }

      // Use cached API call for cart items
      final data = await _performanceService.cachedApiCall(
        'cart_items_$userId',
        () => supabase
            .from('carts')
            .select(
              'cart_item_id, product_name, weight, price, created_at, category',
            )
            .eq('user_id', userId)
            .order('created_at', ascending: false),
        forceRefresh: true, // Force refresh for cart data
        priority: 3,
      );

      final Map<String, List<Map<String, dynamic>>> groupedItems = {};

      for (final item in data) {
        final category = item['category'] ?? 'Uncategorized';
        if (!groupedItems.containsKey(category)) {
          groupedItems[category] = [];
        }

        // Calculate price per kg
        final double weight = double.tryParse(item['weight'].toString()) ?? 0.0;
        final double totalPrice =
            double.tryParse(item['price'].toString()) ?? 0.0;
        final double pricePerKg = weight > 0 ? totalPrice / weight : 0.0;

        groupedItems[category]!.add({
          ...item,
          'price_per_kg': pricePerKg,
          'total_price': totalPrice,
        });
      }

      cartItems.value = groupedItems;
      cartItemCount.value = getTotalItemCount();
      _updateCartTotal();

      // Cache the cart data
      await _performanceService.saveToLocalStorage(
        'cart_items_$userId',
        groupedItems,
      );
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('Error fetching cart items: $e');
    } finally {
      isRefreshing.value = false;
    }
  }

  /// Get total item count with optimization
  int getTotalItemCount() {
    int total = 0;
    for (final category in cartItems.values) {
      total += category.length;
    }
    return total;
  }

  /// Ultra-fast clear cart
  Future<void> clearCart() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User is not logged in.');
      }

      await supabase.from('carts').delete().eq('user_id', userId);

      cartItems.clear();
      cartItemCount.value = 0;
      cartTotal.value = 0.0;

      // Clear cached data
      await _performanceService.saveToLocalStorage('cart_items_$userId', {});
      await _performanceService.saveToLocalStorage('cart_item_count', 0);
      await _performanceService.saveToLocalStorage('cart_total', 0.0);

      _showSuccessSnackbar('Cart Cleared', 'All items removed from cart');
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('Error clearing cart: $e');
      _showErrorSnackbar('Error', 'Failed to clear cart');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get cart total price with optimization
  double getCartTotalPrice() {
    return cartTotal.value;
  }

  /// Refresh cart data with optimization
  Future<void> refreshCart() async {
    await fetchCartItems();
  }

  /// Show success snackbar with optimization
  void _showSuccessSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: EdgeInsets.all(MediaQuery.of(Get.context!).size.width * 0.04),
      borderRadius: MediaQuery.of(Get.context!).size.width * 0.025,
    );
  }

  /// Show error snackbar with optimization
  void _showErrorSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: EdgeInsets.all(MediaQuery.of(Get.context!).size.width * 0.04),
      borderRadius: MediaQuery.of(Get.context!).size.width * 0.025,
    );
  }

  /// Get performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    return {
      'cartItemCount': cartItemCount.value,
      'cartTotal': cartTotal.value,
      'isLoading': isLoading.value,
      'isRefreshing': isRefreshing.value,
      'productCacheSize': _productCache.length,
      'isInitialized': _isInitialized,
    };
  }

  @override
  void onClose() {
    _autoSaveTimer?.cancel();
    _cacheCleanupTimer?.cancel();
    _saveCartState();
    super.onClose();
  }
}
