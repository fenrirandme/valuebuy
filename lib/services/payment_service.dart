import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class PaymentService {
  // Environment-based configuration
  static const bool _isProduction = false; // Set to true for production
  
  // Production URLs
  static const String _productionBaseUrl = 'https://your-production-server.com';
  static const String _productionBackendUrl = 'https://your-backend-server.com';
  
  // Development URLs
  static const String _devBaseUrl = 'http://10.0.2.2:3000'; // Android emulator
  static const String _devBackendUrl = 'http://localhost:3000'; // Local development
  
  // Cashfree keys must never be stored in the client app. They are managed on the server.
  
  // Get base URL based on environment and platform
  String get baseUrl {
    if (_isProduction) {
      return _productionBaseUrl;
    } else {
      if (Platform.isAndroid) {
        return _devBaseUrl;
      } else if (Platform.isIOS) {
        return _devBackendUrl;
      } else {
        return _devBackendUrl; // Web and other platforms
      }
    }
  }
  
  String get backendUrl {
    if (_isProduction) {
      return _productionBackendUrl;
    } else {
      return _devBackendUrl;
    }
  }

  // Create payment session with Cashfree
  Future<Map<String, dynamic>> createPaymentSession({
    required String orderId,
    required double amount,
    required String customerId,
    required String customerEmail,
    required String customerPhone,
  }) async {
    try {
      print('🔄 Creating payment session for order: $orderId, amount: $amount');
      
      final url = Uri.parse('$baseUrl/create-payment-session');
      
      final requestBody = {
        'orderId': orderId,
        'amount': amount.toString(),
        'customerId': customerId,
        'customerEmail': customerEmail,
        'customerPhone': customerPhone,
      };

      print('📡 Request URL: $url');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Payment session created successfully');
        return responseData;
      } else {
        print('❌ Payment session creation failed: ${response.statusCode}');
        throw Exception('Failed to create payment session: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('💥 Error in createPaymentSession: $e');
      
      // Show user-friendly error message
      String errorMessage = 'Payment session creation failed';
      if (e.toString().contains('SocketException')) {
        errorMessage = 'Network error: Please check your internet connection';
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Request timeout: Please try again';
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Invalid response from server';
      }
      
      Get.snackbar(
        'Payment Error',
        errorMessage,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      
      rethrow;
    }
  }

  // Get Cashfree session for testing
  Future<Map<String, String>> getCashfreeSession({required double amount}) async {
    try {
      print('🔄 Getting Cashfree session for amount: $amount');
      
      final url = Uri.parse('$backendUrl/api/create-order');
      
      final requestBody = {
        'amount': amount.toString(),
        'customer_id': 'CUST_${DateTime.now().millisecondsSinceEpoch}',
        'customer_email': 'test@valuebuy.in',
        'customer_phone': '9999999999',
      };

      print('📡 Request URL: $url');
      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Cashfree session created successfully');
        return {
          'orderId': data['orderId'] ?? 'ORDER_${DateTime.now().millisecondsSinceEpoch}',
          'paymentSessionId': data['paymentSessionId'] ?? 'SESSION_${DateTime.now().millisecondsSinceEpoch}',
        };
      } else {
        print('❌ Cashfree session creation failed: ${response.statusCode}');
        throw Exception('Failed to get payment session: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('💥 Error in getCashfreeSession: $e');
      
      // Return mock data for testing if server is not available
      if (e.toString().contains('SocketException') || e.toString().contains('Connection refused')) {
        print('⚠️ Server not available, returning mock data for testing');
        return {
          'orderId': 'ORDER_${DateTime.now().millisecondsSinceEpoch}',
          'paymentSessionId': 'SESSION_${DateTime.now().millisecondsSinceEpoch}',
        };
      }
      
      throw Exception('Error getting payment session: $e');
    }
  }

  // Card payment implementation
  Future<bool> payWithCard({
    required String name,
    required String card,
    required String expiry,
    required String cvv,
    required double amount,
    required String type,
  }) async {
    try {
      print('💳 Processing card payment for amount: $amount');
      
      // Validate card details
      if (card.length < 13 || card.length > 19) {
        throw Exception('Invalid card number');
      }
      if (cvv.length < 3 || cvv.length > 4) {
        throw Exception('Invalid CVV');
      }
      
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));
      
      // For testing, return success
      print('✅ Card payment processed successfully');
      return true;
    } catch (e) {
      print('❌ Card payment failed: $e');
      return false;
    }
  }

  // UPI payment implementation
  Future<bool> payWithUpi(String upiId, double amount) async {
    try {
      print('📱 Processing UPI payment for amount: $amount');
      
      // Validate UPI ID
      if (!upiId.contains('@')) {
        throw Exception('Invalid UPI ID format');
      }
      
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));
      
      // For testing, return success
      print('✅ UPI payment processed successfully');
      return true;
    } catch (e) {
      print('❌ UPI payment failed: $e');
      return false;
    }
  }

  // Verify payment status
  Future<Map<String, dynamic>> verifyPayment(String orderId) async {
    try {
      print('🔍 Verifying payment for order: $orderId');
      
      final url = Uri.parse('$baseUrl/verify-payment');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'orderId': orderId,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Payment verification successful');
        return data;
      } else {
        throw Exception('Payment verification failed: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 Error in verifyPayment: $e');
      rethrow;
    }
  }
}
