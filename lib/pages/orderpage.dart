import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:valuebuyin/controllers/order_controller.dart';
import 'package:valuebuyin/widgets/order_timeline.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:intl/intl.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.products});
  final List products;

  @override
  _OrdersPageState createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    int initialTab = 0;
    if (Get.arguments != null && Get.arguments is Map && Get.arguments['tabIndex'] != null) {
      initialTab = Get.arguments['tabIndex'] ?? 0;
    }
    _tabController = TabController(length: 2, vsync: this, initialIndex: initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatOrderDate(Map<String, dynamic> order) {
    try {
      if (order['created_at'] != null) {
        return DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(order['created_at']));
      } else if (order['date'] != null) {
        return order['date'].toString();
      } else {
        return 'N/A';
      }
    } catch (e) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find<OrderController>();
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Orders',
            style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Get.offAllNamed('/home');
              }
            },
            splashRadius: 24,
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.orangeAccent[700],
            labelColor: Colors.orangeAccent[700],
            unselectedLabelColor: Colors.grey,
            indicatorWeight: 3.0,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: screenWidth * 0.045),
            tabs: const [Tab(text: 'Ongoing'), Tab(text: 'History')],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            Obx(() {
              if (orderController.ongoingOrders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inbox,
                        size: screenWidth * 0.22,
                        color: Colors.orangeAccent[700]!.withOpacity(0.12),
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Text(
                        'No ongoing orders',
                        style: TextStyle(
                          fontSize: screenWidth * 0.055,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'You can order from home',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      ElevatedButton.icon(
                        onPressed: () => Get.offAllNamed('/home'),
                        icon: Icon(Icons.home, size: screenWidth * 0.05),
                        label: Text('Back to Home', style: TextStyle(fontSize: screenWidth * 0.04)),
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
              return ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.04),
                itemCount: orderController.ongoingOrders.length,
                itemBuilder: (context, index) {
                  final order = orderController.ongoingOrders[orderController.ongoingOrders.length - 1 - index];
                  final canCancel = orderController.canCancelOrder(order);
                  final items = order['items'] as Map<String, List<Map<String, dynamic>>>;
                  return Card(
                    elevation: 6,
                    margin: EdgeInsets.symmetric(vertical: screenHeight * 0.012),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(screenWidth * 0.04)),
                    shadowColor: Colors.orangeAccent[700]!.withOpacity(0.10),
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.045),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${order['orderNumber'] ?? 'N/A'}',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.05,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                _formatOrderDate(order),
                                style: TextStyle(
                                  fontSize: screenWidth * 0.038,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          Text(
                            'Rs.${order['amount']?.toStringAsFixed(2) ?? '0.00'}',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: Colors.orangeAccent[700],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          ...items.keys.map((category) {
                            final products = items[category]!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.042,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                ...products.map((product) {
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: Image.network(
                                        product['image'],
                                        width: screenWidth * 0.1,
                                        height: screenWidth * 0.1,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Container(
                                            width: screenWidth * 0.1,
                                            height: screenWidth * 0.1,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.broken_image, color: Colors.grey[400], size: screenWidth * 0.06),
                                          );
                                        },
                                      ),
                                    ),
                                    title: Text(
                                      product['name'],
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.038,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Qty: ${product['weight']}',
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.032,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          }),
                          SizedBox(height: screenHeight * 0.012),
                          OrderTimeline(
                            status: order['status'] ?? 'Pending',
                            trackingStatus: (order['trackingStatus'] ?? []).map<Map<String, dynamic>>((e) {
                              return {
                                'status': e['status'] ?? '',
                                'timestamp': (e['timestamp'] != null && e['timestamp'].toString().isNotEmpty)
                                    ? e['timestamp']
                                    : 'N/A',
                              };
                            }).toList(),
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (canCancel)
                                OutlinedButton(
                                  onPressed: () {
                                    orderController.cancelOrder(order);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                                    ),
                                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.012),
                                  ),
                                  child: Text('Cancel Order', style: TextStyle(fontSize: screenWidth * 0.04)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
            // History Tab
            Obx(() {
              if (orderController.orderHistory.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: screenWidth * 0.22,
                        color: Colors.orangeAccent[700]!.withOpacity(0.12),
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Text(
                        'No order history',
                        style: TextStyle(
                          fontSize: screenWidth * 0.055,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'You haven\'t placed any orders yet.',
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.all(screenWidth * 0.04),
                itemCount: orderController.orderHistory.length,
                itemBuilder: (context, index) {
                  final order = orderController.orderHistory[orderController.orderHistory.length - 1 - index];
                  final items = order['items'] as Map<String, List<Map<String, dynamic>>>;
                  return Card(
                    elevation: 6,
                    margin: EdgeInsets.symmetric(vertical: screenHeight * 0.012),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(screenWidth * 0.04)),
                    shadowColor: Colors.orangeAccent[700]!.withOpacity(0.10),
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.045),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Order #${order['orderNumber'] ?? 'N/A'}',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.05,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                order['date'] ?? '',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.038,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          Text(
                            'Rs.${order['amount']?.toStringAsFixed(2) ?? '0.00'}',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: Colors.orangeAccent[700],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          ...items.keys.map((category) {
                            final products = items[category]!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.042,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                ...products.map((product) {
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: Image.network(
                                        product['image'],
                                        width: screenWidth * 0.1,
                                        height: screenWidth * 0.1,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return Container(
                                            width: screenWidth * 0.1,
                                            height: screenWidth * 0.1,
                                            color: Colors.grey[200],
                                            child: Icon(Icons.broken_image, color: Colors.grey[400], size: screenWidth * 0.06),
                                          );
                                        },
                                      ),
                                    ),
                                    title: Text(
                                      product['name'],
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.038,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Qty: ${product['weight']}',
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.032,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          }),
                          SizedBox(height: screenHeight * 0.012),
                          OrderTimeline(
                            status: order['status'] ?? 'Pending',
                            trackingStatus: (order['trackingStatus'] ?? []).map<Map<String, dynamic>>((e) {
                              return {
                                'status': e['status'] ?? '',
                                'timestamp': (e['timestamp'] != null && e['timestamp'].toString().isNotEmpty)
                                    ? e['timestamp']
                                    : 'N/A',
                              };
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
        bottomNavigationBar: NavigationMenu(
          currentIndex: 1, // 1 for Orders
          onTap: (index) {
            if (index == 0) Get.offAllNamed('/home');
            if (index == 1) Get.offAllNamed('/orders');
            if (index == 2) Get.offAllNamed('/profile');
            // Add more as needed
          },
        ),
      );
    
  }
}

