import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/pages/product_detail_page.dart';
import 'package:valuebuyin/widgets/product_card.dart';

class CategoryList extends StatefulWidget {
  final String category;

  const CategoryList({required this.category, super.key});

  @override
  _CategoryListState createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  late Future<List<Map<String, dynamic>>> productsFuture;
  static final Map<String, List<Map<String, dynamic>>> _cache = {};

  @override
  void initState() {
    super.initState();
    productsFuture = _fetchProductsByCategory(widget.category);
  }

  Future<List<Map<String, dynamic>>> _fetchProductsByCategory(
    String category,
  ) async {
    // Check cache first
    if (_cache.containsKey(category)) {
      return _cache[category]!;
    }

    try {
      final response = await Supabase.instance.client
          .from('products')
          .select(
            'product_name, weight, price_0_5, price_6_25, price_26_50, price_51_100, price_100_above, image_url, description, category',
          )
          .eq('category', category)
          .limit(50); // Limit results for better performance

      final List<Map<String, dynamic>> products =
          List<Map<String, dynamic>>.from(response);

      // Cache the results
      _cache[category] = products;

      return products;
    } catch (e) {
      debugPrint('Failed to fetch products for $category: $e');
      return [];
    }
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
    final crossAxisCount = (screenWidth / 180).floor();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            } else if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            } else if (!snapshot.hasData || (snapshot.data?.isEmpty ?? true)) {
              return _buildEmptyState();
            }

            final products = snapshot.data!;
            return _buildProductGrid(products, crossAxisCount);
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Error loading products',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                productsFuture = _fetchProductsByCategory(widget.category);
              });
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No products available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new products',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(
    List<Map<String, dynamic>> products,
    int crossAxisCount,
  ) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount < 2 ? 2 : crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.73,
      ),
      itemCount: products.length,
      // Add caching for better performance
      cacheExtent: 1000,
      itemBuilder: (context, index) {
        final product = products[index];
        final weight =
            double.tryParse(product['weight']?.toString() ?? '0') ?? 0.0;
        final price = _getPriceForWeight(product, weight);

        return ProductCard(
          key: ValueKey(product['product_name'] ?? 'unknown'),
          image: product['image_url'] ?? '',
          image_url: product['image_url'] ?? '',
          name: product['product_name'] ?? 'Unknown',
          weight: product['weight']?.toString() ?? '0',
          price_0_5: product['price_0_5'] ?? 0.0,
          price_6_25: product['price_6_25'] ?? 0.0,
          price_26_50: product['price_26_50'] ?? 0.0,
          price_51_100: product['price_51_100'] ?? 0.0,
          price_100_above: product['price_100_above'] ?? 0.0,
          category: product['category'] ?? 'Unknown',
          onTap: () => _navigateToProductDetail(product, products, index),
        );
      },
    );
  }

  void _navigateToProductDetail(
    Map<String, dynamic> product,
    List<Map<String, dynamic>> products,
    int index,
  ) {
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
        'products': products.isNotEmpty ? products : [],
        'currentIndex': index,
        'parentIndex': index,
      },
    );
  }

  // Clear cache when widget is disposed
  @override
  void dispose() {
    // Optionally clear cache to free memory
    // _cache.clear();
    super.dispose();
  }
}
