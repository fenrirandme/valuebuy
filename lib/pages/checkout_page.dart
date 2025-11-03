// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:uuid/uuid.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// import 'package:valuebuyin/controllers/address_controller.dart';
// import 'package:valuebuyin/nav_bar.dart';
// import 'package:valuebuyin/pages/address/address_page.dart';
// import 'package:valuebuyin/pages/adress/address_page.dart';
// import 'package:valuebuyin/pages/order_status_page.dart';
// import 'package:valuebuyin/pages/cart/cart_controller.dart';

// class CheckoutPage extends StatefulWidget {
//   final Map<String, List<Map<String, dynamic>>> cartItems;
//   final double subtotal;

//   const CheckoutPage({
//     required this.cartItems,
//     required this.subtotal,
//     super.key,
//   });

//   @override
//   _CheckoutPageState createState() => _CheckoutPageState();
// }

// class _CheckoutPageState extends State<CheckoutPage> {
//   String _selectedDeliveryOption = 'Delivery';
//   String _selectedPaymentMethod = 'Cash on Delivery';
//   bool _isOnlinePayment = false;
//   String _selectedOnlinePaymentMethod = 'Debit Card';
//   bool _isLoading = false;
//   double _dynamicSubtotal = 0.0;
//   int? _selectedAddressId;
//   final PaymentService _paymentService = PaymentService();

//   double get tax => _dynamicSubtotal * 0.004;
//   double get deliveryFee => _selectedDeliveryOption == 'Delivery' ? 50.0 : 0.0;
//   double get total => _dynamicSubtotal + tax + deliveryFee;

//   @override
//   void initState() {
//     super.initState();
//     Get.find<AddressController>().fetchAddresses();
//     _dynamicSubtotal = widget.subtotal;
//     final addressController = Get.find<AddressController>();
//     addressController.fetchAddresses().then((_) {
//       final addresses = addressController.addresses;
//       if (addresses.isNotEmpty) {
//         setState(() {
//           final defaultAddress =
//               addressController.getDefaultAddress() ?? addresses[0];
//           _selectedAddressId = defaultAddress.id;
//         });
//       }
//     });
//     _updateSubtotal();
//   }

//   void _updateSubtotal() {
//     double newSubtotal = 0.0;
//     widget.cartItems.forEach((category, products) {
//       newSubtotal += products.fold(
//         0,
//         (sum, product) => sum + (product['total_price'] as double),
//       );
//     });
//     setState(() {
//       _dynamicSubtotal = newSubtotal;
//     });
//   }

//   void _deleteProduct(String category, Map<String, dynamic> product) {
//     final cartController = Get.find<CartController>();
//     cartController.removeFromCart(category, product);
//     setState(() {
//       widget.cartItems[category]?.remove(product);
//       if (widget.cartItems[category]?.isEmpty ?? false) {
//         widget.cartItems.remove(category);
//       }
//     });
//     _updateSubtotal();
//     Get.snackbar(
//       'Success',
//       '${product['product_name']} removed from cart.',
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: Colors.green,
//       colorText: Colors.white,
//     );
//   }

//   Future<void> _initiateCashfreePayment({
//     required String fullName,
//     required String phoneNumber,
//     required String address,
//   }) async {
//     try {
//       final orderId = 'ORD_${const Uuid().v4()}';
//       final customerId = Get.find<CartController>().supabase.auth.currentUser?.id ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
//       final userEmail = Get.find<CartController>().supabase.auth.currentUser?.email ?? 'guest@example.com';
//       final customerEmail = userEmail.isNotEmpty ? userEmail : 'guest@example.com';
//       final customerPhone = phoneNumber;

//       print('Initiating Cashfree payment for order: $orderId');

//       final paymentSession = await _paymentService.createPaymentSession(
//         orderId: orderId,
//         amount: total,
//         customerId: customerId,
//         customerEmail: customerEmail,
//         customerPhone: customerPhone,
//       );

//       final paymentSessionId = paymentSession['payment_session_id'];

//       if (paymentSessionId != null) {
//         Get.snackbar(
//           'Success',
//           'Payment session created successfully! Session ID: $paymentSessionId',
//           snackPosition: SnackPosition.TOP,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//         );

//         // Placeholder for Cashfree SDK integration
//         // Integrate cashfree_pg_sdk here: await CashfreePGSDK.doPayment(paymentSessionId);
//       } else {
//         throw Exception('Payment session ID not received');
//       }
//     } catch (e) {
//       print('Error in _initiateCashfreePayment: $e');
//       Get.snackbar(
//         'Error',
//         'Payment initiation failed: $e',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final double screenWidth = MediaQuery.of(context).size.width;
//     final double screenHeight = MediaQuery.of(context).size.height;
//     final CartController cartController = Get.find<CartController>();
//     final AddressController addressController = Get.find<AddressController>();

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         title: const Text(
//           'Checkout',
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//           ),
//           textAlign: TextAlign.center,
//         ),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.orangeAccent[700]),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.all(screenWidth * 0.04),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSectionTitle('Selected Items', screenWidth),
//               widget.cartItems.isEmpty
//                   ? const Center(
//                       child: Text(
//                         'No selected items',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                     )
//                   : Column(
//                       children: widget.cartItems.entries.map((entry) {
//                         final category = entry.key;
//                         final products = entry.value;
//                         return ExpansionTile(
//                           title: Text(
//                             category,
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                           children: products.map((product) {
//                             return Card(
//                               elevation: 2,
//                               margin: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 4,
//                               ),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               child: ListTile(
//                                 contentPadding: const EdgeInsets.all(8),
//                                 leading: product['image_url'] != null
//                                     ? ClipRRect(
//                                         borderRadius: BorderRadius.circular(8),
//                                         child: Image.network(
//                                           product['image_url'],
//                                           width: 50,
//                                           height: 50,
//                                           fit: BoxFit.cover,
//                                           errorBuilder: (
//                                             context,
//                                             error,
//                                             stackTrace,
//                                           ) => const Icon(Icons.broken_image),
//                                         ),
//                                       )
//                                     : const Icon(
//                                         Icons.image,
//                                         size: 50,
//                                       ),
//                                 title: Text(
//                                   product['product_name'],
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                                 subtitle: Text(
//                                   'Weight: ${product['weight']} kg\nPrice: Rs. ${product['total_price'].toStringAsFixed(2)}',
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.grey[600],
//                                   ),
//                                 ),
//                                 trailing: IconButton(
//                                   icon: const Icon(
//                                     Icons.delete,
//                                     color: Colors.redAccent,
//                                   ),
//                                   onPressed: () {
//                                     _deleteProduct(category, product);
//                                   },
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                         );
//                       }).toList(),
//                     ),
//               SizedBox(height: screenHeight * 0.02),
//               _buildSectionTitle('Delivery Option', screenWidth),
//               _buildDeliveryOption(
//                 'Delivery',
//                 'FREE (Rs. 50 if applicable)',
//                 _selectedDeliveryOption == 'Delivery',
//                 () => setState(() => _selectedDeliveryOption = 'Delivery'),
//                 screenWidth,
//                 screenHeight,
//               ),
//               if (_selectedDeliveryOption == 'Delivery') ...[
//                 SizedBox(height: screenHeight * 0.02),
//                 _buildSectionTitle('Select Delivery Address', screenWidth),
//                 _buildAddressDropdown(
//                   screenWidth,
//                   screenHeight,
//                   addressController,
//                 ),
//               ],
//               SizedBox(height: screenHeight * 0.02),
//               _buildSectionTitle('Payment Method', screenWidth),
//               _buildPaymentMethodSection(screenWidth, screenHeight),
//               SizedBox(height: screenHeight * 0.02),
//               _buildSectionTitle('Order Summary', screenWidth),
//               _buildOrderSummary(screenWidth),
//               SizedBox(height: screenHeight * 0.03),
//               ElevatedButton(
//                 onPressed: _isLoading
//                     ? null
//                     : () async {
//                         final selectedAddress = addressController.addresses
//                             .firstWhereOrNull(
//                               (address) => address.id == _selectedAddressId,
//                             );
//                         if (_selectedDeliveryOption == 'Delivery' &&
//                             selectedAddress == null) {
//                           Get.snackbar(
//                             'Error',
//                             'Please select a delivery address.',
//                             snackPosition: SnackPosition.BOTTOM,
//                             backgroundColor: Colors.red,
//                             colorText: Colors.white,
//                           );
//                           return;
//                         }
//                         if (widget.cartItems.isEmpty) {
//                           Get.snackbar(
//                             'Error',
//                             'No items selected. Please select items to proceed.',
//                             snackPosition: SnackPosition.BOTTOM,
//                             backgroundColor: Colors.red,
//                             colorText: Colors.white,
//                           );
//                           return;
//                         }
//                         final confirm = await showDialog<bool>(
//                           context: context,
//                           builder: (context) => AlertDialog(
//                             title: const Text('Confirm Order'),
//                             content: const Text(
//                               'Are you sure you want to place this order?',
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context, false),
//                                 child: const Text('Cancel'),
//                               ),
//                               ElevatedButton(
//                                 onPressed: () => Navigator.pop(context, true),
//                                 child: const Text('Confirm'),
//                               ),
//                             ],
//                           ),
//                         );
//                         if (confirm != true) return;
//                         setState(() => _isLoading = true);
//                         try {
//                           final fullName = selectedAddress?.fullName ?? '';
//                           final address = selectedAddress != null
//                               ? '${selectedAddress.flatHouseNo}, ${selectedAddress.area}, ${selectedAddress.street}, ${selectedAddress.cityTown}, ${selectedAddress.pincode}'
//                               : '';
//                           final phoneNumber = selectedAddress?.mobileNumber ?? '';

//                           if (_isOnlinePayment) {
//                             await _initiateCashfreePayment(
//                               fullName: fullName,
//                               phoneNumber: phoneNumber,
//                               address: address,
//                             );
//                           } else {
//                             final success = await cartController.placeOrder(
//                               fullName: fullName,
//                               address: address,
//                               phoneNumber: phoneNumber,
//                               subtotal: _dynamicSubtotal,
//                               tax: tax,
//                               deliveryFee: deliveryFee,
//                               total: total,
//                               paymentMethod: _selectedPaymentMethod,
//                             );

//                             setState(() => _isLoading = false);
//                             if (success) {
//                               Get.snackbar(
//                                 'Success',
//                                 'Order placed successfully!',
//                                 snackPosition: SnackPosition.TOP,
//                                 backgroundColor: Colors.green,
//                                 colorText: Colors.white,
//                               );
//                               Navigator.pushReplacement(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) =>
//                                       const OrderStatusPage(isSuccess: true),
//                                 ),
//                               );
//                             } else {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => OrderStatusPage(
//                                     isSuccess: false,
//                                     onTryAgain: () => Navigator.pop(context),
//                                   ),
//                                 ),
//                               );
//                             }
//                           }
//                         } catch (e) {
//                           setState(() => _isLoading = false);
//                           Get.snackbar(
//                             'Error',
//                             'Failed to process order: $e',
//                             snackPosition: SnackPosition.BOTTOM,
//                             backgroundColor: Colors.red,
//                             colorText: Colors.white,
//                           );
//                         }
//                       },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orangeAccent[700],
//                   padding: EdgeInsets.symmetric(
//                     vertical: screenHeight * 0.02,
//                     horizontal: screenWidth * 0.1,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   elevation: 5,
//                 ),
//                 child: _isLoading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : Text(
//                         'Checkout Rs.${total.toStringAsFixed(2)}',
//                         style: TextStyle(
//                           fontSize: screenWidth * 0.045,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: NavigationMenu(
//         currentIndex: 2,
//         onTap: (index) {
//           if (index == 0) {
//             Navigator.popUntil(context, (route) => route.isFirst);
//           }
//         },
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title, double screenWidth) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
//       child: Text(
//         title,
//         style: TextStyle(
//           fontSize: screenWidth * 0.045,
//           fontWeight: FontWeight.bold,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }

//   Widget _buildDeliveryOption(
//     String title,
//     String subtitle,
//     bool isSelected,
//     VoidCallback onTap,
//     double screenWidth,
//     double screenHeight,
//   ) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
//         padding: EdgeInsets.all(screenWidth * 0.04),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 1,
//               blurRadius: 5,
//               offset: const Offset(0, 2),
//             ),
//           ],
//           border: Border.all(
//             color: isSelected ? Colors.orangeAccent[700]! : Colors.transparent,
//             width: 2,
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: screenWidth * 0.04,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 Text(
//                   subtitle,
//                   style: TextStyle(
//                     fontSize: screenWidth * 0.035,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//             Radio<String>(
//               value: title,
//               groupValue: _selectedDeliveryOption,
//               onChanged: (value) => setState(() => _selectedDeliveryOption = value!),
//               activeColor: Colors.orangeAccent[700],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAddressDropdown(
//     double screenWidth,
//     double screenHeight,
//     AddressController addressController,
//   ) {
//     return Obx(() {
//       final addresses = addressController.addresses;
//       if (addresses.isEmpty) {
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               padding: EdgeInsets.all(screenWidth * 0.04),
//               decoration: BoxDecoration(
//                 color: Colors.grey[100],
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.1),
//                     spreadRadius: 1,
//                     blurRadius: 5,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: const Text(
//                 'No addresses available',
//                 style: TextStyle(color: Colors.grey, fontSize: 16),
//               ),
//             ),
//             SizedBox(height: screenHeight * 0.01),
//             TextButton.icon(
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => const AddressPage()),
//                 );
//               },
//               icon: Icon(Icons.add, color: Colors.orangeAccent[700]),
//               label: Text(
//                 'Add New Address',
//                 style: TextStyle(color: Colors.orangeAccent[700], fontSize: 14),
//               ),
//             ),
//           ],
//         );
//       }

//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 1,
//                   blurRadius: 5,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//               border: Border.all(color: Colors.grey[300]!, width: 1),
//             ),
//             child: DropdownButton<int>(
//               value: _selectedAddressId,
//               hint: const Text('Select an address'),
//               isExpanded: true,
//               underline: const SizedBox(),
//               items: addresses.map((address) {
//                 return DropdownMenuItem<int>(
//                   value: address.id,
//                   child: Text(
//                     '${address.fullName}, ${address.flatHouseNo}, ${address.area}, ${address.cityTown}',
//                     style: TextStyle(
//                       fontSize: screenWidth * 0.04,
//                       color: Colors.black87,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 );
//               }).toList(),
//               onChanged: (value) {
//                 setState(() {
//                   _selectedAddressId = value;
//                 });
//               },
//             ),
//           ),
//           SizedBox(height: screenHeight * 0.01),
//           TextButton.icon(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => const AddressPage()),
//               );
//             },
//             icon: Icon(Icons.add, color: Colors.orangeAccent[700]),
//             label: Text(
//               'Add New Address',
//               style: TextStyle(color: Colors.orangeAccent[700], fontSize: 14),
//             ),
//           ),
//         ],
//       );
//     });
//   }

//   Widget _buildPaymentMethodSection(double screenWidth, double screenHeight) {
//     return Column(
//       children: [
//         GestureDetector(
//           onTap: () {
//             setState(() {
//               _selectedPaymentMethod = 'Cash on Delivery';
//               _isOnlinePayment = false;
//             });
//           },
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 300),
//             margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
//             padding: EdgeInsets.all(screenWidth * 0.04),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 1,
//                   blurRadius: 5,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//               border: Border.all(
//                 color: _selectedPaymentMethod == 'Cash on Delivery' &&
//                         !_isOnlinePayment
//                     ? Colors.orangeAccent[700]!
//                     : Colors.transparent,
//                 width: 2,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.money,
//                       size: screenWidth * 0.06,
//                       color: Colors.black87,
//                     ),
//                     SizedBox(width: screenWidth * 0.02),
//                     Text(
//                       'Cash on Delivery',
//                       style: TextStyle(
//                         fontSize: screenWidth * 0.04,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Radio<String>(
//                   value: 'Cash on Delivery',
//                   groupValue: _isOnlinePayment ? '' : _selectedPaymentMethod,
//                   onChanged: (value) {
//                     setState(() {
//                       _selectedPaymentMethod = value!;
//                       _isOnlinePayment = false;
//                     });
//                   },
//                   activeColor: Colors.orangeAccent[700],
//                 ),
//               ],
//             ),
//           ),
//         ),
//         Row(
//           children: [
//             Checkbox(
//               value: _isOnlinePayment,
//               onChanged: (value) {
//                 setState(() {
//                   _isOnlinePayment = value!;
//                   if (_isOnlinePayment) {
//                     _selectedPaymentMethod = _selectedOnlinePaymentMethod;
//                   } else {
//                     _selectedPaymentMethod = 'Cash on Delivery';
//                   }
//                 });
//               },
//               activeColor: Colors.orangeAccent[700],
//             ),
//             const Text(
//               'Pay Online',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//         ),
//         if (_isOnlinePayment)
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
//             margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 1,
//                   blurRadius: 5,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//               border: Border.all(color: Colors.grey[300]!, width: 1),
//             ),
//             child: DropdownButton<String>(
//               value: _selectedOnlinePaymentMethod,
//               isExpanded: true,
//               underline: const SizedBox(),
//               items: ['UPI', 'Debit Card', 'Credit Card'].map((method) {
//                 return DropdownMenuItem<String>(
//                   value: method,
//                   child: Row(
//                     children: [
//                       Icon(
//                         method == 'UPI'
//                             ? Icons.payment
//                             : method == 'Debit Card'
//                                 ? Icons.credit_card
//                                 : Icons.credit_score,
//                         color: Colors.orangeAccent[700],
//                       ),
//                       SizedBox(width: screenWidth * 0.02),
//                       Text(
//                         method,
//                         style: TextStyle(
//                           fontSize: screenWidth * 0.04,
//                           color: Colors.black87,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//               onChanged: (value) {
//                 setState(() {
//                   _selectedOnlinePaymentMethod = value!;
//                   _selectedPaymentMethod = value;
//                 });
//               },
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildOrderSummary(double screenWidth) {
//     return Container(
//       padding: EdgeInsets.all(screenWidth * 0.04),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             spreadRadius: 1,
//             blurRadius: 5,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           _buildSummaryRow('Subtotal', _dynamicSubtotal, screenWidth),
//           _buildSummaryRow('Tax (0.4%)', tax, screenWidth),
//           _buildSummaryRow(
//             _selectedDeliveryOption == 'Delivery' ? 'Delivery Fee' : 'Pick Up',
//             deliveryFee,
//             screenWidth,
//           ),
//           Divider(color: Colors.grey[300]),
//           _buildSummaryRow('Total:', total, screenWidth, isTotal: true),
//         ],
//       ),
//     );
//   }

//   Widget _buildSummaryRow(
//     String title,
//     double amount,
//     double screenWidth, {
//     bool isTotal = false,
//   }) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: screenWidth * 0.01),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: screenWidth * 0.04,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//               color: isTotal ? Colors.black87 : Colors.grey[600],
//             ),
//           ),
//           Text(
//             'Rs.${amount.toStringAsFixed(2)}',
//             style: TextStyle(
//               fontSize: screenWidth * 0.04,
//               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//               color: isTotal ? Colors.black87 : Colors.grey[600],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class PaymentService {
//   // static const String baseUrl = 'https://your-production-server.com'; // Use your production server URL
//   // Keys must not be stored client-side; obtain sessions from your backend
  
//   Uri? get url => null;

//   Future<Map<String, dynamic>> createPaymentSession({
//     required String orderId,
//     required double amount,
//     required String customerId,
//     required String customerEmail,
//     required String customerPhone,
//   }) async {
//     // final url = Uri.parse('$baseUrl/create-payment-session');

//     final body = jsonEncode({
//       'orderId': orderId,
//       'amount': amount,
//       'customerId': customerId,
//       'customerEmail': customerEmail,
//       'customerPhone': customerPhone,
//       'apiKey': cashfreeApiKey,
//       'secretKey': cashfreeSecretKey,
//     });

//     try {
//       final response = await http.post(
//         url!,
//         headers: {
//           'Content-Type': 'application/json',
//         },
//         body: body,
//       );

//       print('Response status: ${response.statusCode}');
//       print('Response body: ${response.body}');

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body) as Map<String, dynamic>;
//       } else {
//         throw Exception('Unexpected response: ${response.statusCode} - ${response.body}');
//       }
//     } catch (e) {
//       if (e.toString().contains('FormatException')) {
//         throw Exception('Invalid response from server: Received HTML instead of JSON. Check the endpoint and credentials.');
//       }
//       throw Exception('Error initiating payment: $e');
//     }
//   }
// }












import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:valuebuyin/controllers/address_controller.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/pages/address/address_page.dart';
import 'package:valuebuyin/pages/adress/address_page.dart';
import 'package:valuebuyin/pages/order_status_page.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/pages/payment/debit_card_page.dart';
import 'package:valuebuyin/pages/payment/credit_card_page.dart';
import 'package:valuebuyin/pages/payment/upi_page.dart';
import 'package:valuebuyin/services/payment_service.dart';

class CheckoutPage extends StatefulWidget {
  final Map<String, List<Map<String, dynamic>>> cartItems;
  final double subtotal;

  const CheckoutPage({
    required this.cartItems,
    required this.subtotal,
    super.key,
  });

  @override
  _CheckoutPageState createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _selectedDeliveryOption = 'Delivery';
  String _selectedPaymentMethod = 'Cash on Delivery';
  bool _isOnlinePayment = false;
  String _selectedOnlinePaymentMethod = 'Debit Card';
  bool _isLoading = false;
  double _dynamicSubtotal = 0.0;
  int? _selectedAddressId;
  final PaymentService _paymentService = PaymentService();

  double get tax => _dynamicSubtotal * 0.004;
  double get deliveryFee => _selectedDeliveryOption == 'Delivery' ? 50.0 : 0.0;
  double get total => _dynamicSubtotal + tax + deliveryFee;

  @override
  void initState() {
    super.initState();
    Get.find<AddressController>().fetchAddresses();
    _dynamicSubtotal = widget.subtotal;
    final addressController = Get.find<AddressController>();
    addressController.fetchAddresses().then((_) {
      final addresses = addressController.addresses;
      if (addresses.isNotEmpty) {
        setState(() {
          final defaultAddress =
              addressController.getDefaultAddress() ?? addresses[0];
          _selectedAddressId = defaultAddress.id;
        });
      }
    });
    _updateSubtotal();
  }

  void _updateSubtotal() {
    double newSubtotal = 0.0;
    widget.cartItems.forEach((category, products) {
      newSubtotal += products.fold(
        0,
        ( sums, product) => sums + (product['total_price'] as double),
      );
    });
    setState(() {
      _dynamicSubtotal = newSubtotal;
    });
  }

  void _deleteProduct(String category, Map<String, dynamic> product) {
    final cartController = Get.find<CartController>();
    cartController.removeFromCart(category, product);
    setState(() {
      widget.cartItems[category]?.remove(product);
      if (widget.cartItems[category]?.isEmpty ?? false) {
        widget.cartItems.remove(category);
      }
    });
    _updateSubtotal();
    Get.snackbar(
      'Success',
      '${product['product_name']} removed from cart.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  Future<void> _navigateToPaymentPage({
    required String fullName,
    required String phoneNumber,
    required String address,
  }) async {
    try {
      final orderId = 'ORD_${DateTime.now().millisecondsSinceEpoch}';
      final customerId = Get.find<CartController>().supabase.auth.currentUser?.id ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
      final customerEmail = Get.find<CartController>().supabase.auth.currentUser?.email ?? 'guest@example.com';

      final paymentSession = await _paymentService.createPaymentSession(
        orderId: orderId,
        amount: total,
        customerId: customerId,
        customerEmail: customerEmail,
        customerPhone: phoneNumber,
      );

      final paymentSessionId = paymentSession['payment_session_id'];

      if (paymentSessionId != null) {
        Widget targetPage;
        switch (_selectedOnlinePaymentMethod) {
          case 'Debit Card':
            targetPage = DebitCardPage(
              paymentSessionId: paymentSessionId,
              orderId: orderId,
              amount: total,
              fullName: fullName,
              phoneNumber: phoneNumber,
              address: address,
            );
            break;
          case 'Credit Card':
            targetPage = CreditCardPage(
              paymentSessionId: paymentSessionId,
              orderId: orderId,
              amount: total,
              fullName: fullName,
              phoneNumber: phoneNumber,
              address: address,
            );
            break;
          case 'UPI':
            targetPage = UpiPage(
              paymentSessionId: paymentSessionId,
              orderId: orderId,
              amount: total,
              fullName: fullName,
              phoneNumber: phoneNumber,
              address: address,
            );
            break;
          default:
            throw Exception('Invalid payment method');
        }

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => targetPage),
        );
      } else {
        throw Exception('Payment session ID not received');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Payment initiation failed: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final CartController cartController = Get.find<CartController>();
    final AddressController addressController = Get.find<AddressController>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.orangeAccent[700]),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Selected Items', screenWidth),
              widget.cartItems.isEmpty
                  ? const Center(
                      child: Text(
                        'No selected items',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : Column(
                      children: widget.cartItems.entries.map((entry) {
                        final category = entry.key;
                        final products = entry.value;
                        return ExpansionTile(
                          title: Text(
                            category,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          children: products.map((product) {
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(8),
                                leading: product['image_url'] != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          product['image_url'],
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => const Icon(Icons.broken_image),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.image,
                                        size: 50,
                                      ),
                                title: Text(
                                  product['product_name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Text(
                                  'Weight: ${product['weight']} kg\nPrice: Rs. ${product['total_price'].toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    _deleteProduct(category, product);
                                  },
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }).toList(),
                    ),
              SizedBox(height: screenHeight * 0.02),
              _buildSectionTitle('Delivery Option', screenWidth),
              _buildDeliveryOption(
                'Delivery',
                'FREE (Rs. 50 if applicable)',
                _selectedDeliveryOption == 'Delivery',
                () => setState(() => _selectedDeliveryOption = 'Delivery'),
                screenWidth,
                screenHeight,
              ),
              if (_selectedDeliveryOption == 'Delivery') ...[
                SizedBox(height: screenHeight * 0.02),
                _buildSectionTitle('Select Delivery Address', screenWidth),
                _buildAddressDropdown(
                  screenWidth,
                  screenHeight,
                  addressController,
                ),
              ],
              SizedBox(height: screenHeight * 0.02),
              _buildSectionTitle('Payment Method', screenWidth),
              _buildPaymentMethodSection(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.02),
              _buildSectionTitle('Order Summary', screenWidth),
              _buildOrderSummary(screenWidth),
              SizedBox(height: screenHeight * 0.03),
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        final selectedAddress = addressController.addresses
                            .firstWhereOrNull(
                              (address) => address.id == _selectedAddressId,
                            );
                        if (_selectedDeliveryOption == 'Delivery' &&
                            selectedAddress == null) {
                          Get.snackbar(
                            'Error',
                            'Please select a delivery address.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }
                        if (widget.cartItems.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'No items selected. Please select items to proceed.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Confirm Order'),
                            content: const Text(
                              'Are you sure you want to place this order?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Confirm'),
                              ),
                            ],
                          ),
                        );
                        if (confirm != true) return;
                        setState(() => _isLoading = true);
                        try {
                          final fullName = selectedAddress?.fullName ?? '';
                          final address = selectedAddress != null
                              ? '${selectedAddress.flatHouseNo}, ${selectedAddress.area}, ${selectedAddress.street}, ${selectedAddress.cityTown}, ${selectedAddress.pincode}'
                              : '';
                          final phoneNumber = selectedAddress?.mobileNumber ?? '';

                          if (_isOnlinePayment) {
                            await _navigateToPaymentPage(
                              fullName: fullName,
                              phoneNumber: phoneNumber,
                              address: address,
                            );
                          } else {
                            final success = await cartController.placeOrder(
                              fullName: fullName,
                              address: address,
                              phoneNumber: phoneNumber,
                              subtotal: _dynamicSubtotal,
                              tax: tax,
                              deliveryFee: deliveryFee,
                              total: total,
                              paymentMethod: _selectedPaymentMethod,
                            );

                            setState(() => _isLoading = false);
                            if (success) {
                              Get.snackbar(
                                'Success',
                                'Order placed successfully!',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                              );
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const OrderStatusPage(isSuccess: true),
                                ),
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderStatusPage(
                                    isSuccess: false,
                                    onTryAgain: () => Navigator.pop(context),
                                  ),
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          setState(() => _isLoading = false);
                          Get.snackbar(
                            'Error',
                            'Failed to process order: $e',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent[700],
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.02,
                    horizontal: screenWidth * 0.1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Checkout Rs.${total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: screenWidth * 0.045,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationMenu(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, double screenWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
      child: Text(
        title,
        style: TextStyle(
          fontSize: screenWidth * 0.045,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildDeliveryOption(
    String title,
    String subtitle,
    bool isSelected,
    VoidCallback onTap,
    double screenWidth,
    double screenHeight,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isSelected ? Colors.orangeAccent[700]! : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            Radio<String>(
              value: title,
              groupValue: _selectedDeliveryOption,
              onChanged: (value) => setState(() => _selectedDeliveryOption = value!),
              activeColor: Colors.orangeAccent[700],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressDropdown(
    double screenWidth,
    double screenHeight,
    AddressController addressController,
  ) {
    return Obx(() {
      final addresses = addressController.addresses;
      if (addresses.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'No addresses available',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddressPage()),
                );
              },
              icon: Icon(Icons.add, color: Colors.orangeAccent[700]),
              label: Text(
                'Add New Address',
                style: TextStyle(color: Colors.orangeAccent[700], fontSize: 14),
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            child: DropdownButton<int>(
              value: _selectedAddressId,
              hint: const Text('Select an address'),
              isExpanded: true,
              underline: const SizedBox(),
              items: addresses.map((address) {
                return DropdownMenuItem<int>(
                  value: address.id,
                  child: Text(
                    '${address.fullName}, ${address.flatHouseNo}, ${address.area}, ${address.cityTown}',
                    style: TextStyle(
                      fontSize: screenWidth * 0.04,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAddressId = value;
                });
              },
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddressPage()),
              );
            },
            icon: Icon(Icons.add, color: Colors.orangeAccent[700]),
            label: Text(
              'Add New Address',
              style: TextStyle(color: Colors.orangeAccent[700], fontSize: 14),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPaymentMethodSection(double screenWidth, double screenHeight) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedPaymentMethod = 'Cash on Delivery';
              _isOnlinePayment = false;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: _selectedPaymentMethod == 'Cash on Delivery' &&
                        !_isOnlinePayment
                    ? Colors.orangeAccent[700]!
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.money,
                      size: screenWidth * 0.06,
                      color: Colors.black87,
                    ),
                    SizedBox(width: screenWidth * 0.02),
                    Text(
                      'Cash on Delivery',
                      style: TextStyle(
                        fontSize: screenWidth * 0.04,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Radio<String>(
                  value: 'Cash on Delivery',
                  groupValue: _isOnlinePayment ? '' : _selectedPaymentMethod,
                  onChanged: (value) {
                    setState(() {
                      _selectedPaymentMethod = value!;
                      _isOnlinePayment = false;
                    });
                  },
                  activeColor: Colors.orangeAccent[700],
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Checkbox(
              value: _isOnlinePayment,
              onChanged: (value) {
                setState(() {
                  _isOnlinePayment = value!;
                  if (_isOnlinePayment) {
                    _selectedPaymentMethod = _selectedOnlinePaymentMethod;
                  } else {
                    _selectedPaymentMethod = 'Cash on Delivery';
                  }
                });
              },
              activeColor: Colors.orangeAccent[700],
            ),
            const Text(
              'Pay Online',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        if (_isOnlinePayment)
          Container(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            margin: EdgeInsets.symmetric(vertical: screenHeight * 0.01),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            child: DropdownButton<String>(
              value: _selectedOnlinePaymentMethod,
              isExpanded: true,
              underline: const SizedBox(),
              items: ['UPI', 'Debit Card', 'Credit Card'].map((method) {
                return DropdownMenuItem<String>(
                  value: method,
                  child: Row(
                    children: [
                      Icon(
                        method == 'UPI'
                            ? Icons.payment
                            : method == 'Debit Card'
                                ? Icons.credit_card
                                : Icons.credit_score,
                        color: Colors.orangeAccent[700],
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Text(
                        method,
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedOnlinePaymentMethod = value!;
                  _selectedPaymentMethod = value;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _buildOrderSummary(double screenWidth) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSummaryRow('Subtotal', _dynamicSubtotal, screenWidth),
          _buildSummaryRow('Tax (0.4%)', tax, screenWidth),
          _buildSummaryRow(
            _selectedDeliveryOption == 'Delivery' ? 'Delivery Fee' : 'Pick Up',
            deliveryFee,
            screenWidth,
          ),
          Divider(color: Colors.grey[300]),
          _buildSummaryRow('Total:', total, screenWidth, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String title,
    double amount,
    double screenWidth, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.01),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black87 : Colors.grey[600],
            ),
          ),
          Text(
            'Rs.${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black87 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}