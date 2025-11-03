import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:valuebuyin/controllers/order_controller.dart';
import 'package:valuebuyin/widgets/order_timeline.dart';
import 'package:valuebuyin/pages/order_tracking_page.dart';

class OngoingOrdersPage extends StatelessWidget {
  const OngoingOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find<OrderController>();
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    orderController.fetchOrders();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
            onPressed: () => Navigator.pop(context),
            splashRadius: 24,
          ),
          bottom: TabBar(
            labelColor: Colors.orangeAccent[700],
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.orangeAccent[700],
            indicatorWeight: 3.0,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: screenWidth * 0.045),
            tabs: const [Tab(text: 'Ongoing'), Tab(text: 'History')],
          ),
        ),
        body: TabBarView(
          children: [
            Obx(
              () =>
                  orderController.isLoading.value
                      ? const Center(child: CircularProgressIndicator())
                      : orderController.ongoingOrders.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: screenWidth * 0.22,
                              height: screenWidth * 0.22,
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent[700]!.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.warning_amber_rounded,
                                size: screenWidth * 0.12,
                                color: Colors.orangeAccent[700],
                              ),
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
                          ],
                        ),
                      )
                      : ListView.builder(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        itemCount: orderController.ongoingOrders.length,
                        itemBuilder: (context, index) {
                          final order = orderController.ongoingOrders[index];
                          return OrderCard(
                            order: order,
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          );
                        },
                      ),
            ),
            Obx(
              () =>
                  orderController.isLoading.value
                      ? const Center(child: CircularProgressIndicator())
                      : orderController.orderHistory.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: screenWidth * 0.22,
                              height: screenWidth * 0.22,
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent[700]!.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.history,
                                size: screenWidth * 0.12,
                                color: Colors.orangeAccent[700],
                              ),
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
                      )
                      : ListView.builder(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        itemCount: orderController.orderHistory.length,
                        itemBuilder: (context, index) {
                          final order = orderController.orderHistory[index];
                          return OrderCard(
                            order: order,
                            screenWidth: screenWidth,
                            screenHeight: screenHeight,
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final double screenWidth;
  final double screenHeight;

  const OrderCard({
    required this.order,
    required this.screenWidth,
    required this.screenHeight,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = Get.find<OrderController>();

    // Robustly handle items
    List<Map<String, dynamic>> items = [];
    if (order['items'] != null) {
      if (order['items'] is Map<String, dynamic>) {
        final selectedItems = order['items']['Selected'];
        if (selectedItems is List) {
          items = selectedItems.cast<Map<String, dynamic>>();
        }
      } else if (order['items'] is List) {
        items = order['items'].cast<Map<String, dynamic>>();
      }
    }

    // Robustly handle tracking status
    List<Map<String, dynamic>> trackingStatus = [];
    if (order['tracking_status'] != null && order['tracking_status'] is List) {
      trackingStatus = order['tracking_status'].map<Map<String, dynamic>>((e) {
        return {
          'status': e['status'] ?? '',
          'timestamp': e['timestamp'] ?? '',
        };
      }).toList();
    }

    final canCancel = orderController.canCancelOrder(order);

    // Find order status for display
    final String orderStatus = order['status'] ?? 'Pending';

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
                  'Order #${order['order_number'] ?? order['orderNumber'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '\u20b9${order['amount']?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                    color: Colors.orangeAccent[700],
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.012),
            Row(
              children: [
                Icon(Icons.calendar_today, size: screenWidth * 0.045, color: Colors.grey[600]),
                SizedBox(width: screenWidth * 0.015),
                Text(
                  order['created_at'] != null ? DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(order['created_at'])) : 'N/A',
                  style: TextStyle(fontSize: screenWidth * 0.038, color: Colors.grey[700]),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03, vertical: screenHeight * 0.004),
                  decoration: BoxDecoration(
                    color: orderStatus == 'Delivered'
                        ? Colors.green.withOpacity(0.12)
                        : orderStatus == 'Cancelled'
                            ? Colors.red.withOpacity(0.12)
                            : Colors.orangeAccent[700]!.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                  child: Text(
                    orderStatus,
                    style: TextStyle(
                      fontSize: screenWidth * 0.038,
                      fontWeight: FontWeight.w600,
                      color: orderStatus == 'Delivered'
                          ? Colors.green[700]
                          : orderStatus == 'Cancelled'
                              ? Colors.red
                              : Colors.orangeAccent[700],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.012),
            Divider(thickness: 1, color: Colors.grey[200]),
            SizedBox(height: screenHeight * 0.012),
            Text(
              'Items:',
              style: TextStyle(
                fontSize: screenWidth * 0.042,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: screenHeight * 0.008),
            ...items.map((item) => Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.004),
              child: Row(
                children: [
                  Icon(Icons.circle, size: screenWidth * 0.022, color: Colors.orangeAccent[700]),
                  SizedBox(width: screenWidth * 0.012),
                  Expanded(
                    child: Text(
                      '${item['product_name'] ?? item['name'] ?? 'Product'} x${item['quantity'] ?? 1}',
                      style: TextStyle(fontSize: screenWidth * 0.038, color: Colors.grey[800]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '\u20b9${item['total_price']?.toStringAsFixed(2) ?? '0.00'}',
                    style: TextStyle(fontSize: screenWidth * 0.038, color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )),
            if (trackingStatus.isNotEmpty) ...[
              SizedBox(height: screenHeight * 0.012),
              OrderTimeline(status: orderStatus, trackingStatus: trackingStatus),
            ],
            SizedBox(height: screenHeight * 0.012),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canCancel)
                  OutlinedButton(
                    onPressed: () => orderController.cancelOrder(order),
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
                SizedBox(width: screenWidth * 0.02),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => OrderTrackingPage(order: order));
                  },
                  icon: Icon(Icons.track_changes, size: screenWidth * 0.045),
                  label: Text('Track Order', style: TextStyle(fontSize: screenWidth * 0.04)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.025),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.012),
                    elevation: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
        
      ),
      
      
    );
  }
  
  
}
