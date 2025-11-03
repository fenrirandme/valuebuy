import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

Future<List<Map<String, dynamic>>> fetchProducts() async {
  try {
    final response = await Supabase.instance.client.from('products').select();

    if (response == null || response.isEmpty) {
      throw Exception('No products found');
    }

    return List<Map<String, dynamic>>.from(response);
  } catch (e) {
    throw Exception('Failed to fetch products: $e');
  }
}

class ProductCard extends StatelessWidget {
  final String image;
  final String name;
  final String weight;
  final double price_0_5;
  final double price_6_25;
  final double price_26_50;
  final double price_51_100;
  final double price_100_above;
  final String image_url;
  final String category;
  final VoidCallback? onTap;

  const ProductCard({
    required this.image,
    required this.name,
    required this.weight,
    required this.price_0_5,
    required this.price_6_25,
    required this.price_26_50,
    required this.price_51_100,
    required this.price_100_above,
    required this.image_url,
    required this.category,
    this.onTap,
    super.key,
  });

  /// Determines the correct price based on the weight.
  double getPriceForWeight(double weight) {
    if (weight <= 5) {
      return price_0_5;
    } else if (weight <= 25) {
      return price_6_25;
    } else if (weight <= 50) {
      return price_26_50;
    } else if (weight <= 100) {
      return price_51_100;
    } else {
      return price_100_above;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double parsedWeight = double.tryParse(weight) ?? 0.0;
    final double price = getPriceForWeight(parsedWeight);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(screenWidth),
            _buildProductDetails(screenWidth, price),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(double screenWidth) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(8),
        topRight: Radius.circular(8),
      ),
      child: _buildOptimizedImage(screenWidth),
    );
  }

  Widget _buildOptimizedImage(double screenWidth) {
    if ((image ?? '').startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: image ?? '',
        height: screenWidth * 0.3,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => _buildImagePlaceholder(screenWidth),
        errorWidget: (context, url, error) => _buildImageError(screenWidth),
        memCacheWidth: 300, // Optimize memory usage
        memCacheHeight: 300,
      );
    } else if ((image ?? '').isNotEmpty) {
      // For local assets
      return Image.asset(
        image ?? '',
        height: screenWidth * 0.3,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) => _buildImageError(screenWidth),
      );
    } else {
      return _buildImageError(screenWidth);
    }
  }

  Widget _buildImagePlaceholder(double screenWidth) {
    return Container(
      height: screenWidth * 0.3,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
        ),
      ),
    );
  }

  Widget _buildImageError(double screenWidth) {
    return Container(
      height: screenWidth * 0.3,
      width: double.infinity,
      color: Colors.grey[300],
      child: const Center(
        child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
      ),
    );
  }

  Widget _buildProductDetails(double screenWidth, double price) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProductName(screenWidth),
          SizedBox(height: screenWidth * 0.01),
          _buildProductWeight(screenWidth),
          SizedBox(height: screenWidth * 0.01),
          _buildProductPrice(screenWidth, price),
        ],
      ),
    );
  }

  Widget _buildProductName(double screenWidth) {
    return Text(
      name,
      style: TextStyle(
        fontSize: screenWidth * 0.04,
        fontWeight: FontWeight.bold,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildProductWeight(double screenWidth) {
    return Text(
      'Weight: $weight kg',
      style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey),
    );
  }

  Widget _buildProductPrice(double screenWidth, double price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Rs.${price.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.bold,
            color: Colors.orangeAccent[700],
          ),
        ),
        _buildAddToCartButton(),
      ],
    );
  }

  Widget _buildAddToCartButton() {
    return GetBuilder<CartController>(
      builder: (cartController) {
        return IconButton(
          icon: const Icon(Icons.add_shopping_cart, color: Colors.orangeAccent),
          onPressed: () => _addToCart(cartController),
        );
      },
    );
  }

  void _addToCart(CartController cartController) {
    try {
      final double parsedWeight = double.tryParse(weight) ?? 0.0;
      final double price = getPriceForWeight(parsedWeight);

      cartController.addToCart({
        'category': category,
        'image': image,
        'name': name,
        'weight': weight,
        'price': price,
      }, 1);

      Get.snackbar(
        'Added',
        '$name added to cart',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      Get.snackbar(
        'Error',
        'Failed to add item to cart',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    }
  }
}

// Optimized ProductListPage for better performance
class ProductListPage extends StatefulWidget {
  const ProductListPage({Key? key}) : super(key: key);

  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Map<String, dynamic>>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Colors.orangeAccent[700],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        productsFuture = fetchProducts();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || (snapshot.data?.isEmpty ?? true)) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text('No products found.'),
                ],
              ),
            );
          }

          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            cacheExtent: 1000, // Optimize scrolling performance
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                key: ValueKey(product['product_name']),
                image: product['image_url'] ?? '',
                name: product['product_name'] ?? '',
                weight: product['weight']?.toString() ?? '',
                price_0_5: product['price_0_5'] ?? 0.0,
                price_6_25: product['price_6_25'] ?? 0.0,
                price_26_50: product['price_26_50'] ?? 0.0,
                price_51_100: product['price_51_100'] ?? 0.0,
                price_100_above: product['price_100_above'] ?? 0.0,
                image_url: product['image_url'] ?? '',
                category: product['category'] ?? '',
                onTap: () {
                  Get.snackbar('Product Selected', product['product_name']);
                },
              );
            },
          );
        },
      ),
    );
  }
}
