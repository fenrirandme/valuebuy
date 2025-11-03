import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Assuming you're using GetX for state management
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart'; // Import your CartController
import 'package:cached_network_image/cached_network_image.dart'; // Added for CachedNetworkImage

Future<List<Map<String, dynamic>>> fetchProducts() async {
  try {
    final response = await Supabase.instance.client
        .from('products') // Replace 'products' with your table name
        .select(
          'product_name, description, price_0_5, image_url, weight, category',
        );

    if (response == null || response.isEmpty) {
      throw Exception('No products found');
    }

    return List<Map<String, dynamic>>.from(response);
  } catch (e) {
    throw Exception('Failed to fetch products: $e');
  }
}

class ProductDetailPage extends StatefulWidget {
  final String image;
  final String name;
  final String weight;
  final double price; // Base price per unit
  final String category;
  final String description;
  final List<Map<String, dynamic>> products;
  final int currentIndex;
  final int parentIndex;

  const ProductDetailPage({
    required this.image,
    required this.name,
    required this.weight,
    required this.price,
    required this.category,
    required this.description,
    required this.products,
    required this.currentIndex,
    required this.parentIndex,
    super.key,
  });

  @override
  _ProductDetailPageState createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage>
    with TickerProviderStateMixin {
  final CartController cartController = Get.find<CartController>();
  final TextEditingController weightController = TextEditingController();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  double totalPrice = 0.0;
  bool _isLoading = false;
  bool _isImageLoading = true;
  String? _imageError;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeData();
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
  }

  void _initializeData() {
    weightController.text = widget.weight;
    totalPrice = widget.price;

    // Start animations
    _fadeController.forward();
    _slideController.forward();
    _scaleController.forward();
  }

  /// Determines the correct price column based on the entered weight.
  double getPriceForWeight(double weight) {
    final product = widget.products[widget.currentIndex];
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

  /// Updates the total price based on the entered weight.
  void updateTotalPrice() {
    final enteredWeight = double.tryParse(weightController.text) ?? 0.0;
    final pricePerUnit = getPriceForWeight(enteredWeight);
    setState(() {
      totalPrice = enteredWeight * pricePerUnit; // Calculate total price
    });
  }

  Future<void> _addToCart() async {
    final enteredWeight = double.tryParse(weightController.text.trim()) ?? 0.0;

    if (enteredWeight <= 0) {
      Get.snackbar(
        'Invalid Weight',
        'Please enter a valid weight greater than 0.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final product = {
        'name': widget.name,
        'image': widget.image,
        'category': widget.category,
        'price_per_unit': getPriceForWeight(enteredWeight),
      };

      await cartController.addToCart(product, enteredWeight);

      Get.snackbar(
        'Success',
        'Product added to cart successfully!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );
      // Navigate to cart page after successful add
      Get.toNamed('/cart');
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add product to cart: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.orangeAccent[700],
            size: screenWidth * 0.06,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Product Details',
          style: TextStyle(
            color: Colors.black87,
            fontSize: screenWidth * 0.055,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsets.only(right: screenWidth * 0.03),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: (Colors.orangeAccent[700] ?? Colors.orangeAccent)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.shopping_cart,
                      color: Colors.orangeAccent[700],
                      size: screenWidth * 0.06,
                    ),
                    onPressed: () => Get.toNamed('/cart'),
                  ),
                ),
                Obx(() {
                  int itemCount = cartController.getTotalItemCount();
                  return itemCount > 0
                      ? Positioned(
                        right: screenWidth * 0.01,
                        top: screenWidth * 0.01,
                        child: Container(
                          padding: EdgeInsets.all(screenWidth * 0.01),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Text(
                            itemCount > 99 ? '99+' : '$itemCount',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenWidth * 0.025,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                      : const SizedBox.shrink();
                }),
              ],
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: double.infinity,
                      height: screenHeight * 0.35,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(screenWidth * 0.03),
                        child: Stack(
                          children: [
                            if (_isImageLoading)
                              Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.orangeAccent[700] ??
                                        Colors.orangeAccent,
                                  ),
                                ),
                              ),
                            Image.network(
                              widget.image,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                              loadingBuilder: (
                                context,
                                child,
                                loadingProgress,
                              ) {
                                if (loadingProgress == null) {
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    if (mounted) {
                                      setState(() {
                                        _isImageLoading = false;
                                      });
                                    }
                                  });
                                  return child;
                                }
                                return Center(
                                  child: CircularProgressIndicator(
                                    value:
                                        loadingProgress.expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.orangeAccent[700] ??
                                          Colors.orangeAccent,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                setState(() {
                                  _isImageLoading = false;
                                  _imageError = 'Failed to load image';
                                });
                                return Container(
                                  color: Colors.grey[200],
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        size: screenWidth * 0.15,
                                        color: Colors.grey[400],
                                      ),
                                      SizedBox(height: screenHeight * 0.01),
                                      Text(
                                        'Image not available',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.04,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.03),

                  // Product Name
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: TextStyle(
                            fontSize: screenWidth * 0.06,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.005,
                              ),
                              decoration: BoxDecoration(
                                color: (Colors.orangeAccent[700] ??
                                        Colors.orangeAccent)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.02,
                                ),
                              ),
                              child: Text(
                                widget.category,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.035,
                                  color:
                                      Colors.orangeAccent[700] ??
                                      Colors.orangeAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Price Information
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pricing Information',
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        Row(
                          children: [
                            Text(
                              'Base Price: ',
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'Rs.${widget.price.toStringAsFixed(2)} / kg',
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                color:
                                    Colors.orangeAccent[700] ??
                                    Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Weight Input
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Enter Weight',
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: weightController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.025,
                                    ),
                                    borderSide: BorderSide(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.025,
                                    ),
                                    borderSide: BorderSide(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.025,
                                    ),
                                    borderSide: BorderSide(
                                      color:
                                          Colors.orangeAccent[700] ??
                                          Colors.orangeAccent,
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.04,
                                    vertical: screenHeight * 0.015,
                                  ),
                                  hintText: 'Enter weight in kg',
                                  hintStyle: TextStyle(
                                    fontSize: screenWidth * 0.04,
                                    color: Colors.grey[500],
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: screenWidth * 0.045,
                                  fontWeight: FontWeight.w500,
                                ),
                                onChanged: (value) {
                                  updateTotalPrice();
                                },
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.03),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.03,
                                vertical: screenHeight * 0.015,
                              ),
                              decoration: BoxDecoration(
                                color: (Colors.orangeAccent[700] ??
                                        Colors.orangeAccent)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  screenWidth * 0.025,
                                ),
                              ),
                              child: Text(
                                'kg',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.04,
                                  color:
                                      Colors.orangeAccent[700] ??
                                      Colors.orangeAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Total Price
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orangeAccent[700] ?? Colors.orangeAccent,
                          Colors.orangeAccent[500] ?? Colors.orangeAccent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                      boxShadow: [
                        BoxShadow(
                          color: (Colors.orangeAccent[700] ??
                                  Colors.orangeAccent)
                              .withOpacity(0.3),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Price:',
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Rs.${totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: screenWidth * 0.06,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),

                  // Description
                  if (widget.description.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.025,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Description',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.015),
                          Text(
                            widget.description,
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              color: Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: screenHeight * 0.04),

                  // Add to Cart Button
                  SizedBox(
                    width: double.infinity,
                    height: screenHeight * 0.06,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _addToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.orangeAccent[700] ?? Colors.orangeAccent,
                        foregroundColor: Colors.white,
                        elevation: 5,
                        shadowColor: (Colors.orangeAccent[700] ??
                                Colors.orangeAccent)
                            .withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.025,
                          ),
                        ),
                      ),
                      child:
                          _isLoading
                              ? SizedBox(
                                width: screenWidth * 0.05,
                                height: screenWidth * 0.05,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_shopping_cart,
                                    size: screenWidth * 0.05,
                                  ),
                                  SizedBox(width: screenWidth * 0.02),
                                  Text(
                                    'Add to Cart',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.045,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationMenu(currentIndex: 1, onTap: (index) {}),
    );
  }
}
