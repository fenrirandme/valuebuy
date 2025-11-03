import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/pages/checkout_page.dart';
import 'package:valuebuyin/nav_bar.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> with TickerProviderStateMixin {
  final CartController cartController = Get.find<CartController>();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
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
        title: Obx(
          () => Text(
            'Shopping Cart (${cartController.cartItemCount.value})',
            style: TextStyle(
              color: Colors.black87,
              fontSize: screenWidth * 0.055,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: Colors.orangeAccent[700],
              size: screenWidth * 0.06,
            ),
            onPressed: () {
              // Refresh cart data
              Get.snackbar(
                'Refreshed',
                'Cart data refreshed',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 1),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Obx(() {
            if (cartController.cartItems.isEmpty) {
              return _buildEmptyCart(screenWidth, screenHeight);
            }

            return Column(
              children: [
                // Header with selection controls
                _buildSelectionHeader(screenWidth, screenHeight),

                // Cart items list
                Expanded(child: _buildCartItemsList(screenWidth, screenHeight)),

                // Bottom checkout section
                _buildCheckoutSection(screenWidth, screenHeight),
              ],
            );
          }),
        ),
      ),
      bottomNavigationBar: NavigationMenu(currentIndex: 2, onTap: (index) {}),
    );
  }

  Widget _buildEmptyCart(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: screenWidth * 0.3,
            height: screenWidth * 0.3,
            decoration: BoxDecoration(
              color: Colors.orangeAccent[700]!.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: screenWidth * 0.15,
              color: Colors.orangeAccent[700],
            ),
          ),
          SizedBox(height: screenHeight * 0.03),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            'Add some products to get started',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: screenHeight * 0.04),
          ElevatedButton.icon(
            onPressed: () => Get.offAllNamed('/store'),
            icon: Icon(Icons.store, size: screenWidth * 0.04),
            label: Text(
              'Start Shopping',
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

  Widget _buildSelectionHeader(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.all(screenWidth * 0.04),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Transform.scale(
                scale: screenWidth * 0.003,
                child: Checkbox(
                  value: cartController.areAllProductsSelected(),
                  onChanged: (value) {
                    cartController.toggleSelectAll(value ?? false);
                  },
                  activeColor: Colors.orangeAccent[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.01),
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Text(
                'Select All',
                style: TextStyle(
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0.005,
            ),
            decoration: BoxDecoration(
              color: Colors.orangeAccent[700]!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
            ),
            child: Text(
              '${cartController.selectedProducts.length} selected',
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                color: Colors.orangeAccent[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemsList(double screenWidth, double screenHeight) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
      itemCount: cartController.cartItems.length,
      itemBuilder: (context, index) {
        final category = cartController.cartItems.keys.elementAt(index);
        final products = cartController.cartItems[category]!;

        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.02),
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
              // Category header
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent[700]!.withOpacity(0.05),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(screenWidth * 0.025),
                    topRight: Radius.circular(screenWidth * 0.025),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.category,
                      color: Colors.orangeAccent[700],
                      size: screenWidth * 0.05,
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Products in category
              ...products
                  .map(
                    (product) =>
                        _buildCartItem(product, screenWidth, screenHeight),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCartItem(
    Map<String, dynamic> product,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.005,
      ),
      child: Row(
        children: [
          // Selection checkbox
          Transform.scale(
            scale: screenWidth * 0.003,
            child: Checkbox(
              value: cartController.selectedProducts.contains(product),
              onChanged: (value) {
                cartController.toggleProductSelection(product);
              },
              activeColor: Colors.orangeAccent[700],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.01),
              ),
            ),
          ),

          // Product image
          Container(
            width: screenWidth * 0.15,
            height: screenWidth * 0.15,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              child:
                  product['image_url'] != null
                      ? Image.network(
                        product['image_url'],
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => Container(
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey[400],
                                size: screenWidth * 0.06,
                              ),
                            ),
                      )
                      : Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.image,
                          color: Colors.grey[400],
                          size: screenWidth * 0.06,
                        ),
                      ),
            ),
          ),

          SizedBox(width: screenWidth * 0.03),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['product_name'] ?? 'Unknown Product',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: screenHeight * 0.005),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(screenWidth * 0.01),
                      ),
                      child: Text(
                        '${product['weight']} kg',
                        style: TextStyle(
                          fontSize: screenWidth * 0.035,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent[700]!.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(screenWidth * 0.01),
                      ),
                      child: Text(
                        'Rs. ${(product['total_price'] ?? 0.0).toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: screenWidth * 0.035,
                          color: Colors.orangeAccent[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Delete button
          IconButton(
            onPressed: () async {
              final cartItemId = product['cart_item_id'];
              if (cartItemId != null) {
                await cartController.deleteCartItem(cartItemId);
                Get.snackbar(
                  'Success',
                  'Item removed from cart',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                  margin: EdgeInsets.all(screenWidth * 0.04),
                  borderRadius: screenWidth * 0.025,
                );
              } else {
                Get.snackbar(
                  'Error',
                  'Unable to remove item',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                  margin: EdgeInsets.all(screenWidth * 0.04),
                  borderRadius: screenWidth * 0.025,
                );
              }
            },
            icon: Container(
              padding: EdgeInsets.all(screenWidth * 0.02),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: screenWidth * 0.05,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutSection(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(screenWidth * 0.04),
          topRight: Radius.circular(screenWidth * 0.04),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Price summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount:',
                style: TextStyle(
                  fontSize: screenWidth * 0.05,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              Obx(() {
                double totalPrice =
                    cartController.selectedProducts.isNotEmpty
                        ? cartController.getSelectedTotalPrice()
                        : cartController.getTotalPrice();
                return Text(
                  'Rs. ${totalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                    color: Colors.orangeAccent[700],
                  ),
                );
              }),
            ],
          ),

          SizedBox(height: screenHeight * 0.02),

          // Action buttons
          Row(
            children: [
              // Clear cart button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showClearCartDialog(screenWidth, screenHeight);
                  },
                  icon: Icon(Icons.clear_all, size: screenWidth * 0.04),
                  label: Text(
                    'Clear Cart',
                    style: TextStyle(fontSize: screenWidth * 0.04),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red),
                    padding: EdgeInsets.symmetric(
                      vertical: screenHeight * 0.015,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                    ),
                  ),
                ),
              ),

              SizedBox(width: screenWidth * 0.03),

              // Checkout button
              Expanded(
                flex: 2,
                child: Obx(() {
                  bool hasSelectedItems =
                      cartController.selectedProducts.isNotEmpty;
                  return ElevatedButton.icon(
                    onPressed:
                        hasSelectedItems ? () => _proceedToCheckout() : null,
                    icon: Icon(
                      Icons.shopping_cart_checkout,
                      size: screenWidth * 0.04,
                    ),
                    label: Text(
                      'Checkout',
                      style: TextStyle(fontSize: screenWidth * 0.04),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          hasSelectedItems
                              ? Colors.orangeAccent[700]
                              : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.015,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.025,
                        ),
                      ),
                      elevation: hasSelectedItems ? 3 : 0,
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(double screenWidth, double screenHeight) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
        ),
        title: Text(
          'Clear Cart',
          style: TextStyle(
            fontSize: screenWidth * 0.055,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to remove all items from your cart?',
          style: TextStyle(fontSize: screenWidth * 0.04),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              cartController.clearCart();
              Get.snackbar(
                'Success',
                'Cart cleared successfully',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 2),
                margin: EdgeInsets.all(screenWidth * 0.04),
                borderRadius: screenWidth * 0.025,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
            ),
            child: Text(
              'Clear',
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
          ),
        ],
      ),
    );
  }

  void _proceedToCheckout() {
    if (cartController.selectedProducts.isEmpty) {
      Get.snackbar(
        'No Items Selected',
        'Please select items to checkout',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );
      return;
    }

    // Prepare items for checkout
    Map<String, List<Map<String, dynamic>>> itemsToCheckout = {};
    for (var product in cartController.selectedProducts) {
      final category =
          cartController.cartItems.entries
              .firstWhere((entry) => entry.value.contains(product))
              .key;
      if (itemsToCheckout[category] == null) {
        itemsToCheckout[category] = [];
      }
      itemsToCheckout[category]!.add(product);
    }

    Get.toNamed(
      '/checkout',
      arguments: {
        'cartItems': itemsToCheckout,
        'subtotal': cartController.getSelectedTotalPrice(),
      },
    );
  }
}
