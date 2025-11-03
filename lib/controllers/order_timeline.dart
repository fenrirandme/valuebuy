import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderTimeline extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> trackingStatus;
  final List<Map<String, dynamic>> products;

  // Define the full set of statuses in order
  static const List<String> allStatuses = [
    'Ordered',
    'Packed',
    'Shipped',
    'Delivered',
  ];

  const OrderTimeline({
    required this.status,
    this.trackingStatus = const [],
    this.products = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Build a map from status to timestamp for quick lookup
    final Map<String, DateTime> statusTimestamps = {};
    for (final entry in trackingStatus) {
      final s = entry['status']?.toString() ?? '';
      final t = entry['timestamp'];
      if (s.isNotEmpty && t != null) {
        try {
          statusTimestamps[s] =
              t is DateTime ? t : DateTime.parse(t.toString());
        } catch (_) {}
      }
    }

    // Find the current status index
    int currentIndex = allStatuses.indexWhere(
      (s) => s.toLowerCase() == status.toLowerCase(),
    );
    if (currentIndex == -1) currentIndex = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Show products section at the top
        if (products.isNotEmpty) ...[
          Text(
            'Ordered Products:',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Container(
            padding: EdgeInsets.all(screenWidth * 0.03),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children:
                  products.map((product) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: screenHeight * 0.01),
                      child: Row(
                        children: [
                          // Product image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              product['image'] ??
                                  'lib/assets/images/placeholder.png',
                              width: screenWidth * 0.12,
                              height: screenWidth * 0.12,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: screenWidth * 0.12,
                                  height: screenWidth * 0.12,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[600],
                                    size: screenWidth * 0.06,
                                  ),
                                );
                              },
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
                                    fontSize: screenWidth * 0.035,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.005),
                                Text(
                                  'Weight: ${product['weight']?.toStringAsFixed(2) ?? '0.00'} kg',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.03,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  'Price: ₹${product['total_price']?.toStringAsFixed(2) ?? '0.00'}',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.03,
                                    color: Colors.orangeAccent[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
          SizedBox(height: screenHeight * 0.02),
          Text(
            'Order Status Timeline:',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
        ],
        // Timeline
        Column(
          children: List.generate(allStatuses.length, (index) {
            final step = allStatuses[index];
            final isCompleted = index < currentIndex;
            final isCurrent = index == currentIndex;
            final isFuture = index > currentIndex;
            final timestamp = statusTimestamps[step];

            Color dotColor;
            Color lineColor;
            if (isCompleted) {
              dotColor = Colors.green;
              lineColor = Colors.green;
            } else if (isCurrent) {
              dotColor = Colors.orangeAccent[700]!;
              lineColor = Colors.orangeAccent[700]!;
            } else {
              dotColor = Colors.grey[400]!;
              lineColor = Colors.grey[300]!;
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeline dot and line
                Column(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child:
                          isCurrent
                              ? Icon(Icons.check, color: Colors.white, size: 14)
                              : null,
                    ),
                    if (index != allStatuses.length - 1)
                      Container(
                        width: 2,
                        height: screenHeight * 0.05,
                        color: lineColor,
                      ),
                  ],
                ),
                SizedBox(width: screenWidth * 0.04),
                // Status and timestamp
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step,
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          fontWeight:
                              isCurrent ? FontWeight.bold : FontWeight.normal,
                          color:
                              isCompleted || isCurrent
                                  ? Colors.black
                                  : Colors.grey,
                        ),
                      ),
                      Text(
                        timestamp != null
                            ? DateFormat(
                              'dd MMM yyyy, hh:mm a',
                            ).format(timestamp)
                            : (isFuture ? '' : 'Pending...'),
                        style: TextStyle(
                          fontSize: screenWidth * 0.035,
                          color:
                              isCompleted || isCurrent
                                  ? Colors.grey[700]
                                  : Colors.grey[400],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}
