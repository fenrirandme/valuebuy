import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/login%20credentials/login_page.dart';
import 'package:valuebuyin/pages/product_grid_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for 3 seconds to show splash screen
    await Future.delayed(const Duration(seconds: 3));

    try {
      // Check if user is already authenticated
      final session = Supabase.instance.client.auth.currentSession;
      final user = Supabase.instance.client.auth.currentUser;

      print('Splash screen - Session: ${session != null ? 'Valid' : 'None'}');
      print('Splash screen - User: ${user?.email ?? 'None'}');

      if (session != null && user != null) {
        // User is already logged in, navigate to store
        print('User already authenticated: ${user.email}');
        print('Session expires at: ${session.expiresAt}');

        // Check if session is still valid
        if (session.expiresAt != null &&
            DateTime.now().isBefore(
              DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000),
            )) {
          Get.offAllNamed('/store');
        } else {
          print('Session expired, navigating to login');
          Get.offAllNamed('/login');
        }
      } else {
        // User is not authenticated, navigate to login
        print('No active session found, navigating to login');
        Get.offAllNamed('/login');
      }
    } catch (e) {
      print('Error checking authentication: $e');
      // If there's an error, navigate to login as fallback
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: screenWidth * 0.5,
              height: screenWidth * 0.5,
              child: Image.asset(
                'lib/images/valuebuy.in.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Colors.orangeAccent,
              strokeWidth: 3,
            ),
            const SizedBox(height: 20),
            Text(
              'ValueBuyIn',
              style: TextStyle(
                fontSize: screenWidth * 0.08,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent[700],
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Best deals, best value!',
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
