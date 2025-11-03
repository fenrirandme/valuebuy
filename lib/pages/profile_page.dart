import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/login credentials/login_page.dart';
import 'package:valuebuyin/main.dart';
import 'package:valuebuyin/nav_bar.dart';
import 'package:valuebuyin/pages/adress/saved_address_page.dart';
import 'package:valuebuyin/pages/cart/cart_controller.dart';
import 'package:valuebuyin/controllers/address_controller.dart';
import 'package:valuebuyin/services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  final String uid;

  const ProfilePage({Key? key, required this.uid}) : super(key: key);

  Widget _buildInfoCard(String title, String value, double screenWidth) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(screenWidth * 0.025),
      ),
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(
    BuildContext context,
    CartController cartController,
  ) async {
    try {
      // Show loading dialog
      Get.dialog(
        WillPopScope(
          onWillPop: () async => false,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.05),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  MediaQuery.of(context).size.width * 0.025,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.orangeAccent[700] ?? Colors.orangeAccent,
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.width * 0.03),
                  Text(
                    'Logging out...',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.04,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Clear cart and sign out using auth service
      cartController.clearCart();
      final authService = Get.find<AuthService>();
      await authService.signOut();

      // Close loading dialog
      if (Get.isDialogOpen!) Get.back();

      // Show success message
      Get.snackbar(
        'Logout Successful',
        'You have been logged out successfully.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );

      // Navigation will be handled by the auth service
    } catch (e) {
      // Close loading dialog if open
      if (Get.isDialogOpen!) Get.back();

      // Show error message
      Get.snackbar(
        'Logout Error',
        'Failed to log out: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        borderRadius: MediaQuery.of(context).size.width * 0.025,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final CartController cartController = Get.find<CartController>();
    final AddressController addressController = Get.find<AddressController>();

    final RxBool notificationsEnabled = true.obs;
    final RxString selectedLanguage = 'English'.obs;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: screenWidth * 0.055,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.orangeAccent[700],
            size: screenWidth * 0.06,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Card
            Container(
              padding: EdgeInsets.all(screenWidth * 0.05),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: screenWidth * 0.18,
                    height: screenWidth * 0.18,
                    decoration: BoxDecoration(
                      color: Colors.orangeAccent[700],
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (Colors.orangeAccent[700] ??
                                  Colors.orangeAccent)
                              .withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'U',
                        style: TextStyle(
                          fontSize: screenWidth * 0.08,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.04),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FutureBuilder(
                          future:
                              Supabase.instance.client
                                  .from('profiles')
                                  .select('full_name, email')
                                  .eq('id', uid)
                                  .maybeSingle(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Container(
                                height: screenWidth * 0.06,
                                child: LinearProgressIndicator(
                                  backgroundColor: Colors.grey[300],
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                        Colors.orangeAccent[700] ??
                                            Colors.orangeAccent,
                                      ),
                                ),
                              );
                            } else if (snapshot.hasError) {
                              return Text(
                                'Error loading profile',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.045,
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            } else if (snapshot.hasData) {
                              final data = snapshot.data as Map<String, dynamic>?;
                              final fullName = data?['full_name'] ?? 'No Name';
                              return Text(
                                fullName,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.055,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              );
                            } else {
                              return Text(
                                'No Name',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.045,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }
                          },
                        ),
                        SizedBox(height: screenWidth * 0.015),
                        FutureBuilder(
                          future:
                              Supabase.instance.client
                                  .from('profiles')
                                  .select('email')
                                  .eq('id', uid)
                                  .maybeSingle(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Container(
                                height: screenWidth * 0.04,
                                child: LinearProgressIndicator(
                                  backgroundColor: Colors.grey[300],
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                        Colors.orangeAccent[700] ??
                                            Colors.orangeAccent,
                                      ),
                                ),
                              );
                            } else if (snapshot.hasError) {
                              return Text(
                                'Error loading email',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.035,
                                  color: Colors.red,
                                ),
                              );
                            } else if (snapshot.hasData) {
                              final data = snapshot.data as Map<String, dynamic>?;
                              final email = data?['email'] ?? 'No Email';
                              return Text(
                                email,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.04,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                                overflow: TextOverflow.ellipsis,
                              );
                            } else {
                              return Text(
                                'No Email',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.04,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: screenWidth * 0.05),

            // Profile Information Cards
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Column(
                  children: [
                    FutureBuilder(
                      future:
                          Supabase.instance.client
                              .from('profiles')
                              .select('full_name')
                              .eq('id', uid)
                              .maybeSingle(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _buildInfoCard(
                            'Full Name',
                            'Loading...',
                            screenWidth,
                          );
                        } else if (snapshot.hasError) {
                          return _buildInfoCard(
                            'Full Name',
                            'Error loading data',
                            screenWidth,
                          );
                        } else if (snapshot.hasData) {
                          final data = snapshot.data as Map<String, dynamic>?;
                          final fullName = data?['full_name'] ?? 'No Name';
                          return _buildInfoCard(
                            'Full Name',
                            fullName,
                            screenWidth,
                          );
                        } else {
                          return _buildInfoCard(
                            'Full Name',
                            'No Name',
                            screenWidth,
                          );
                        }
                      },
                    ),
                    FutureBuilder(
                      future:
                          Supabase.instance.client
                              .from('users')
                              .select('phone_number')
                              .eq('id', uid)
                              .maybeSingle(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _buildInfoCard(
                            'Phone Number',
                            'Loading...',
                            screenWidth,
                          );
                        } else if (snapshot.hasError) {
                          return _buildInfoCard(
                            'Phone Number',
                            'Error loading data',
                            screenWidth,
                          );
                        } else if (snapshot.hasData) {
                          final data = snapshot.data as Map<String, dynamic>?;
                          final phoneNumber = data?['phone_number']?.toString() ?? 'No Phone Number';
                          return _buildInfoCard(
                            'Phone Number',
                            phoneNumber,
                            screenWidth,
                          );
                        } else {
                          return _buildInfoCard(
                            'Phone Number',
                            'No Phone Number',
                            screenWidth,
                          );
                        }
                      },
                    ),
                    _buildInfoCard(
                      'Email',
                      Supabase.instance.client.auth.currentUser?.email ??
                          'No Email',
                      screenWidth,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: screenWidth * 0.05),

            // Menu Options
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(screenWidth * 0.02),
                      decoration: BoxDecoration(
                        color: (Colors.orangeAccent[700] ??
                                Colors.orangeAccent)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.02,
                        ),
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: Colors.orangeAccent[700],
                        size: screenWidth * 0.06,
                      ),
                    ),
                    title: Text(
                      'Saved Addresses',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: screenWidth * 0.04,
                      color: Colors.grey[400],
                    ),
                    onTap: () {
                      Get.toNamed('/saved_addresses');
                    },
                  ),
                  Divider(height: 1, color: Colors.grey[200]),
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(screenWidth * 0.02),
                      decoration: BoxDecoration(
                        color: (Colors.orangeAccent[700] ??
                                Colors.orangeAccent)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.02,
                        ),
                      ),
                      child: Icon(
                        Icons.history,
                        color: Colors.orangeAccent[700],
                        size: screenWidth * 0.06,
                      ),
                    ),
                    title: Text(
                      'Order History',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: screenWidth * 0.04,
                      color: Colors.grey[400],
                    ),
                    onTap: () {
                      Get.toNamed('/orders');
                    },
                  ),
                  Divider(height: 1, color: Colors.grey[200]),
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(screenWidth * 0.02),
                      decoration: BoxDecoration(
                        color: (Colors.orangeAccent[700] ??
                                Colors.orangeAccent)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.02,
                        ),
                      ),
                      child: Icon(
                        Icons.lock,
                        color: Colors.orangeAccent[700],
                        size: screenWidth * 0.06,
                      ),
                    ),
                    title: Text(
                      'Change Password',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: screenWidth * 0.04,
                      color: Colors.grey[400],
                    ),
                    onTap: () {
                      _showChangePasswordDialog(context, screenWidth);
                    },
                  ),
                  Divider(height: 1, color: Colors.grey[200]),
                  Obx(
                    () => ListTile(
                      leading: Container(
                        padding: EdgeInsets.all(screenWidth * 0.02),
                        decoration: BoxDecoration(
                          color: (Colors.orangeAccent[700] ??
                                  Colors.orangeAccent)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.02,
                          ),
                        ),
                        child: Icon(
                          Icons.notifications,
                          color: Colors.orangeAccent[700],
                          size: screenWidth * 0.06,
                        ),
                      ),
                      title: Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: screenWidth * 0.045,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Switch(
                        value: notificationsEnabled.value,
                        onChanged: (value) {
                          notificationsEnabled.value = value;
                          Get.snackbar(
                            'Notifications',
                            'Toggled to $value',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                            duration: const Duration(seconds: 2),
                          );
                        },
                        activeColor: Colors.orangeAccent[700],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey[200]),
                  ListTile(
                    leading: Container(
                      padding: EdgeInsets.all(screenWidth * 0.02),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.02,
                        ),
                      ),
                      child: Icon(
                        Icons.logout,
                        color: Colors.red,
                        size: screenWidth * 0.06,
                      ),
                    ),
                    title: Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: screenWidth * 0.04,
                      color: Colors.grey[400],
                    ),
                    onTap: () async {
                      await _logout(context, cartController);
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: screenWidth * 0.05),
          ],
        ),
      ),
      bottomNavigationBar: NavigationMenu(currentIndex: 3, onTap: (index) {}),
    );
  }

  void _showChangePasswordDialog(BuildContext context, double screenWidth) {
    final TextEditingController oldPasswordController = TextEditingController();
    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController confirmPasswordController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.03),
          ),
          title: Text(
            'Change Password',
            style: TextStyle(
              fontSize: screenWidth * 0.055,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPasswordController,
                decoration: InputDecoration(
                  labelText: 'Old Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
                obscureText: true,
              ),
              SizedBox(height: screenWidth * 0.03),
              TextField(
                controller: newPasswordController,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
                obscureText: true,
              ),
              SizedBox(height: screenWidth * 0.03),
              TextField(
                controller: confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: Colors.grey[600],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (newPasswordController.text !=
                    confirmPasswordController.text) {
                  Get.snackbar(
                    'Error',
                    'New passwords do not match',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                  return;
                }
                Get.snackbar(
                  'Success',
                  'Password changed successfully!',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
              ),
              child: Text(
                'Change',
                style: TextStyle(
                  fontSize: screenWidth * 0.04,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class OrdersPage {
  const OrdersPage({required List products});
}

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.orangeAccent[700]),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'App Settings',
          style: TextStyle(color: Colors.black, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.info, color: Colors.orangeAccent[700]),
              title: Text(
                'About',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              onTap: () {
                Get.snackbar(
                  'About',
                  'This application is developed for demo purposes.',
                  snackPosition: SnackPosition.TOP,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip, color: Colors.orangeAccent[700]),
              title: Text(
                'Privacy',
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
              onTap: () {
                Get.snackbar(
                  'Privacy',
                  'Privacy policy is not available yet.',
                  snackPosition: SnackPosition.TOP,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
