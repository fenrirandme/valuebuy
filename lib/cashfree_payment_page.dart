import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfdropcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentcomponents/cfpaymentcomponent.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:valuebuyin/services/payment_service.dart';
import 'package:get/get.dart';

class CashfreePaymentPage extends StatefulWidget {
  final double amount;
  final String orderId;
  final String customerEmail;
  final String customerPhone;
  
  const CashfreePaymentPage({
    super.key,
    this.amount = 100.0,
    this.orderId = '',
    this.customerEmail = 'test@valuebuy.in',
    this.customerPhone = '9999999999',
  });

  @override
  State<CashfreePaymentPage> createState() => _CashfreePaymentPageState();
}

class _CashfreePaymentPageState extends State<CashfreePaymentPage> {
  bool isLoading = false;
  bool isPaymentInProgress = false;
  final PaymentService _paymentService = PaymentService();

  void startCashfreePayment(String orderId, String sessionId) {
    try {
      print('🚀 Starting Cashfree payment with orderId: $orderId, sessionId: $sessionId');
      
      final pgService = CFPaymentGatewayService();
      
      // Create session
      final session = CFSessionBuilder()
          .setEnvironment(CFEnvironment.SANDBOX) // Use SANDBOX for testing, PRODUCTION for live
          .setOrderId(orderId)
          .setPaymentSessionId(sessionId)
          .build();
      
      // Set payment components
      final paymentComponent = CFPaymentComponentBuilder()
          .setComponents([
            CFPaymentModes.UPI, 
            CFPaymentModes.CARD, 
            CFPaymentModes.NETBANKING,
            CFPaymentModes.WALLET,
            CFPaymentModes.PAYLATER
          ])
          .build();
      
      // Create drop checkout payment
      final dropCheckoutPayment = CFDropCheckoutPaymentBuilder()
          .setSession(session)
          .setPaymentComponent(paymentComponent)
          .build();
      
      // Set callbacks
      pgService.setCallback(
        // Success callback
        (orderId) {
          print("✅ Payment Success: $orderId");
          setState(() => isPaymentInProgress = false);
          
          Get.snackbar(
            'Payment Successful!',
            'Your payment of ₹${widget.amount} has been processed successfully.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
          
          // Navigate back or to success page
          Future.delayed(const Duration(seconds: 2), () {
            Get.back(result: true);
          });
        },
        // Error callback
        (cfErrorResponse, message) {
          print("❌ Payment Failed: $message");
          setState(() => isPaymentInProgress = false);
          
          Get.snackbar(
            'Payment Failed',
            'Payment failed: $message',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      );
      
      // Start payment
      setState(() => isPaymentInProgress = true);
      pgService.doPayment(dropCheckoutPayment);
      
    } catch (e) {
      print('💥 Error starting Cashfree payment: $e');
      setState(() => isPaymentInProgress = false);
      
      Get.snackbar(
        'Payment Error',
        'Failed to start payment: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> startPaymentFlow() async {
    try {
      setState(() => isLoading = true);
      
      print('🔄 Starting payment flow for amount: ₹${widget.amount}');
      
      // Generate order ID if not provided
      final orderId = widget.orderId.isNotEmpty 
          ? widget.orderId 
          : 'ORDER_${DateTime.now().millisecondsSinceEpoch}';
      
      // Get Cashfree session
      final sessionData = await _paymentService.getCashfreeSession(amount: widget.amount);
      
      print('📦 Session data received: $sessionData');
      
      // Start Cashfree payment
      startCashfreePayment(
        sessionData['orderId']!,
        sessionData['paymentSessionId']!,
      );
      
    } catch (e) {
      print("💥 Error in payment flow: $e");
      setState(() => isLoading = false);
      
      Get.snackbar(
        'Payment Error',
        'Failed to start payment: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cashfree Payment"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange, Colors.white],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Payment Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(60),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.payment,
                    size: 60,
                    color: Colors.orange,
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Amount Display
                Text(
                  '₹${widget.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: 10),
                
                Text(
                  'Payment Amount',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Payment Button
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: (isLoading || isPaymentInProgress) ? null : startPaymentFlow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                    ),
                    child: (isLoading || isPaymentInProgress)
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Processing...',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          )
                        : const Text(
                            'Pay Now',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Security Note
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.security, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your payment is secured by Cashfree',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Payment Methods
                Text(
                  'Payment Methods',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                
                const SizedBox(height: 10),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPaymentMethodIcon('UPI', Icons.phone_android),
                    const SizedBox(width: 20),
                    _buildPaymentMethodIcon('Card', Icons.credit_card),
                    const SizedBox(width: 20),
                    _buildPaymentMethodIcon('Net Banking', Icons.account_balance),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildPaymentMethodIcon(String label, IconData icon) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(icon, color: Colors.orange, size: 25),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
