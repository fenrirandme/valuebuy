import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:valuebuyin/controllers/order_timeline.dart';

class OrderTrackingPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderTrackingPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    final items =
        (order['items']?['Selected'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        [];
    final trackingStatus =
        (order['tracking_status'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Track Order #${order['order_number'] ?? 'N/A'}',
          style: const TextStyle(color: Colors.black, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order['order_number'] ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: screenWidth * 0.045,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.03,
                            vertical: screenHeight * 0.005,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              order['status'] ?? 'Pending',
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            order['status'] ?? 'Pending',
                            style: TextStyle(
                              fontSize: screenWidth * 0.035,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'Total Amount: ₹${order['amount']?.toStringAsFixed(2) ?? '0.00'}',
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                        color: Colors.orangeAccent[700],
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    Text(
                      'Order Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(trackingStatus.isNotEmpty ? trackingStatus.first['timestamp'] : DateTime.now().toIso8601String()))}',
                      style: TextStyle(
                        fontSize: screenWidth * 0.035,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.03),

            // Order Timeline with Products
            OrderTimeline(
              status: order['status'] ?? 'Pending',
              trackingStatus: trackingStatus
                  .map(
                    (e) => {
                      'status': e['status'],
                      'timestamp': DateTime.parse(e['timestamp']),
                    },
                  )
                  .toList(),
              products: items,
            ),

            SizedBox(height: screenHeight * 0.03),

            // Delivery Address
            if (order['address'] != null) ...[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.orangeAccent[700],
                            size: screenWidth * 0.05,
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            'Delivery Address',
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        _formatAddress(order['address']),
                        style: TextStyle(
                          fontSize: screenWidth * 0.035,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: screenHeight * 0.02),

            // Contact Support Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.snackbar(
                    'Contact Support',
                    'Support team will contact you soon!',
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                },
                icon: const Icon(Icons.support_agent, color: Colors.white),
                label: Text(
                  'Need Help? Contact Support',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent[700],
                  padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'packed':
        return Colors.orange;
      case 'ordered':
        return Colors.purple;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatAddress(Map<String, dynamic> address) {
    final fullName = address['fullName'] ?? '';
    final flatHouseNo = address['flatHouseNo'] ?? '';
    final area = address['area'] ?? '';
    final street = address['street'] ?? '';
    final cityTown = address['cityTown'] ?? '';
    final pincode = address['pincode'] ?? '';
    final mobileNumber = address['mobileNumber'] ?? '';

    return '$fullName\n$flatHouseNo, $area, $street\n$cityTown, $pincode\nMobile: $mobileNumber';
  }
  
}
