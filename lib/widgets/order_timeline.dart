import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderTimeline extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> trackingStatus;
  final List<Map<String, dynamic>>? products;

  const OrderTimeline({
    super.key,
    required this.status,
    required this.trackingStatus,
    this.products,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Define all possible order steps
    final List<Map<String, dynamic>> allSteps = [
      {
        'title': 'Ordered',
        'icon': Icons.shopping_cart,
        'description': 'Order has been placed',
      },
      {
        'title': 'Packed',
        'icon': Icons.inventory,
        'description': 'Order is being packed',
      },
      {
        'title': 'Shipped',
        'icon': Icons.local_shipping,
        'description': 'Order is on the way',
      },
      {
        'title': 'Delivered',
        'icon': Icons.check_circle,
        'description': 'Order has been delivered',
      },
    ];

    // Determine current step index
    int currentStepIndex = 0;
    switch (status.toLowerCase()) {
      case 'ordered':
        currentStepIndex = 0;
        break;
      case 'packed':
        currentStepIndex = 1;
        break;
      case 'shipped':
        currentStepIndex = 2;
        break;
      case 'delivered':
        currentStepIndex = 3;
        break;
      default:
        currentStepIndex = 0;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Products Section
        if (products != null && products!.isNotEmpty) ...[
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
                        Icons.shopping_bag,
                        color: Colors.orangeAccent[700],
                        size: screenWidth * 0.05,
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        'Ordered Products',
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  ...products!.map(
                    (product) => Padding(
                      padding: EdgeInsets.only(bottom: screenHeight * 0.01),
                      child: Row(
                        children: [
                          // Product Image Placeholder
                          Container(
                            width: screenWidth * 0.12,
                            height: screenWidth * 0.12,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.image,
                              color: Colors.grey[400],
                              size: screenWidth * 0.06,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['product_name'] ?? 'Unknown Product',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.002),
                                Text(
                                  '${product['weight']?.toStringAsFixed(2) ?? '0.00'} kg',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.03,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${product['total_price']?.toStringAsFixed(2) ?? '0.00'}',
                            style: TextStyle(
                              fontSize: screenWidth * 0.035,
                              fontWeight: FontWeight.bold,
                              color: Colors.orangeAccent[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
        ],

        // Timeline Section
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
                      Icons.timeline,
                      color: Colors.orangeAccent[700],
                      size: screenWidth * 0.05,
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      'Order Timeline',
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                ...List.generate(allSteps.length, (index) {
                  final step = allSteps[index];
                  final isCompleted = index <= currentStepIndex;
                 final isCurrent = index == currentStepIndex;

                  // Find timestamp for this step
                 final match = trackingStatus.firstWhere(
                   (status) =>
                       ((status['status']?.toString() ?? '').toLowerCase()) ==
                       ((step['title']?.toString() ?? '').toLowerCase()),
                   orElse: () => <String, dynamic>{},
                 );

                  String timestampStr = "Not available";
                  if (match.isNotEmpty && match['timestamp'] != null) {
                    try {
                      final dt = DateTime.tryParse(match['timestamp'].toString());
                      if (dt != null) {
                        timestampStr = DateFormat('dd MMM yyyy, hh:mm a').format(dt);
                      }
                    } catch (_) {}
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Icon(
                            step['icon'],
                            color: isCompleted
                                ? Colors.orangeAccent[700]
                                : Colors.grey[400],
                            size: screenWidth * 0.06,
                          ),
                          if (index < allSteps.length - 1)
                            Container(
                              width: 2,
                              height: screenHeight * 0.05,
                              color: isCompleted
                                  ? Colors.orangeAccent[700]
                                  : Colors.grey[300],
                            ),
                        ],
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step['title'],
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                color: isCompleted
                                    ? Colors.orangeAccent[700]
                                    : Colors.grey[600],
                              ),
                            ),
                            Text(
                              step['description'],
                              style: TextStyle(
                                fontSize: screenWidth * 0.032,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              timestampStr,
                              style: TextStyle(
                                fontSize: screenWidth * 0.03,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
