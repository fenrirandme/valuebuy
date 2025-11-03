import 'package:flutter/material.dart';
import 'package:valuebuyin/main.dart';
// import 'package:get/get.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/pages/order_tracking_page.dart';
import 'package:valuebuyin/pages/ongoing_orders_page.dart';
import 'package:valuebuyin/pages/profile_page.dart';
import 'package:get/get.dart';

class OrderStatusPage extends StatelessWidget {
  final bool isSuccess;
  final VoidCallback? onTryAgain;

  const OrderStatusPage({required this.isSuccess, this.onTryAgain, super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    // final CartController cartController = Get.find<CartController>();

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: screenWidth * 0.3,
              height: screenWidth * 0.3,
              decoration: BoxDecoration(
                color: isSuccess ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess ? Icons.check : Icons.close,
                size: screenWidth * 0.15,
                color: Colors.white,
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              isSuccess
                  ? 'Your Order Has Been Accepted!'
                  : 'Oops! Order Failed!',
              style: TextStyle(
                fontSize: screenWidth * 0.06,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              isSuccess
                  ? "We've accepted your order, and we're getting it ready for delivery."
                  : 'Something went wrong while processing your order. Please try again.',
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.grey[600],
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.04),

            // Track Order Button (for success)
            if (isSuccess)
              SizedBox(
                width: screenWidth * 0.8,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    print('Track Order button pressed');
                    // Navigate to ongoing orders page to see all orders
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OngoingOrdersPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes, color: Colors.white),
                  label: Text(
                    'Track My Orders',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent[700],
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.02,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),

            SizedBox(height: screenHeight * 0.02),

            // Try Again Button (for failure)
            if (!isSuccess)
              SizedBox(
                width: screenWidth * 0.8,
                child: ElevatedButton.icon(
                  onPressed: onTryAgain,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: Text(
                    'Try Again',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.02,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),

            SizedBox(height: screenHeight * 0.02),

            // Back Home Button
            SizedBox(
              width: screenWidth * 0.8,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                icon: Icon(Icons.home, color: Colors.orangeAccent[700]),
                label: Text(
                  'Back to Home',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    color: Colors.orangeAccent[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.orangeAccent[700]!),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.05,
                    vertical: screenHeight * 0.02,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationMenu(
        currentIndex: 0, // Set to home index
        onTap: (index) {
          // Handle navigation tap
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        },
      ),
    );
  }
}

class orderpage extends StatelessWidget {
  final List products;

  const orderpage({required this.products, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Page')),
      body: Center(child: Text('Products: ${products.length}')),
    );
    
  }
}
