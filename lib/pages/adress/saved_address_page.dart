import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:valuebuyin/controllers/address_controller.dart';
import 'package:valuebuyin/pages/adress/address_page.dart';
import 'package:valuebuyin/pages/adress/edit_address_page.dart';

class SavedAddressPage extends StatefulWidget {
  const SavedAddressPage({super.key});

  @override
  State<SavedAddressPage> createState() => _SavedAddressPageState();
}

class _SavedAddressPageState extends State<SavedAddressPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final AddressController addressController = Get.find<AddressController>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.orangeAccent[700],
            size: screenWidth * 0.06,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Saved Addresses',
          style: TextStyle(
            color: Colors.black87,
            fontSize: screenWidth * 0.055,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: Colors.orangeAccent[700],
              size: screenWidth * 0.06,
            ),
            onPressed: () {
              Get.snackbar(
                'Refreshed',
                'Addresses refreshed',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 1),
                margin: EdgeInsets.all(screenWidth * 0.04),
                borderRadius: screenWidth * 0.025,
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header section
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(screenWidth * 0.025),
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
                        padding: EdgeInsets.all(screenWidth * 0.03),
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
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Addresses',
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'Manage your delivery addresses',
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Addresses list
                Obx(
                  () => Expanded(
                    child:
                        addressController.addresses.isEmpty
                            ? _buildEmptyState(screenWidth, screenHeight)
                            : _buildAddressesList(
                              screenWidth,
                              screenHeight,
                              addressController,
                            ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Add new address button
                SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.06,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.toNamed('/add_address');
                    },
                    icon: Icon(
                      Icons.add_location_alt,
                      size: screenWidth * 0.05,
                    ),
                    label: Text(
                      'Add New Address',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent[700],
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shadowColor: (Colors.orangeAccent[700] ??
                              Colors.orangeAccent)
                          .withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          screenWidth * 0.025,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: screenWidth * 0.3,
            height: screenWidth * 0.3,
            decoration: BoxDecoration(
              color: (Colors.orangeAccent[700] ?? Colors.orangeAccent)
                  .withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.location_off_outlined,
              size: screenWidth * 0.15,
              color: Colors.orangeAccent[700],
            ),
          ),
          SizedBox(height: screenHeight * 0.03),
          Text(
            'No Addresses Saved',
            style: TextStyle(
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Text(
            'Add your first delivery address to get started',
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressesList(
    double screenWidth,
    double screenHeight,
    AddressController addressController,
  ) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: addressController.addresses.length,
      itemBuilder: (context, index) {
        final address = addressController.addresses[index];
        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.015),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(screenWidth * 0.025),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with name and actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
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
                              Icons.person,
                              color: Colors.orangeAccent[700],
                              size: screenWidth * 0.05,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.03),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  address.fullName,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.05,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  address.mobileNumber,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Action buttons
                    Row(
                      children: [
                        // Edit button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.02,
                            ),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                              size: screenWidth * 0.05,
                            ),
                            onPressed: () {
                              Get.toNamed(
                                '/edit_address',
                                arguments: {'address': address, 'index': index},
                              );
                            },
                          ),
                        ),

                        SizedBox(width: screenWidth * 0.02),

                        // Delete button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.02,
                            ),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: screenWidth * 0.05,
                            ),
                            onPressed: () {
                              _showDeleteDialog(
                                screenWidth,
                                screenHeight,
                                address,
                                addressController,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: screenHeight * 0.015),

                // Address details
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.home_outlined,
                            size: screenWidth * 0.04,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Text(
                              '${address.flatHouseNo}, ${address.area}, ${address.street}',
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: screenHeight * 0.008),

                      Row(
                        children: [
                          Icon(
                            Icons.location_city_outlined,
                            size: screenWidth * 0.04,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Text(
                            '${address.cityTown}, ${address.pincode}',
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      if (address.landmark.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.008),
                        Row(
                          children: [
                            Icon(
                              Icons.place_outlined,
                              size: screenWidth * 0.04,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Text(
                              'Landmark: ${address.landmark}',
                              style: TextStyle(
                                fontSize: screenWidth * 0.04,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Default address badge
                if (address.isDefault)
                  Container(
                    margin: EdgeInsets.only(top: screenHeight * 0.01),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.03,
                      vertical: screenHeight * 0.005,
                    ),
                    decoration: BoxDecoration(
                      color: (Colors.orangeAccent[700] ?? Colors.orangeAccent)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      border: Border.all(
                        color: Colors.orangeAccent[700]!,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          size: screenWidth * 0.035,
                          color: Colors.orangeAccent[700],
                        ),
                        SizedBox(width: screenWidth * 0.01),
                        Text(
                          'Default Address',
                          style: TextStyle(
                            fontSize: screenWidth * 0.035,
                            color: Colors.orangeAccent[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(
    double screenWidth,
    double screenHeight,
    dynamic address,
    AddressController addressController,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.03),
        ),
        title: Row(
          children: [
            Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: screenWidth * 0.06,
            ),
            SizedBox(width: screenWidth * 0.02),
            Text(
              'Delete Address',
              style: TextStyle(
                fontSize: screenWidth * 0.055,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete this address? This action cannot be undone.',
          style: TextStyle(fontSize: screenWidth * 0.04),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                await addressController.deleteAddress(address.id!);
                Get.snackbar(
                  'Success',
                  'Address deleted successfully',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                  margin: EdgeInsets.all(screenWidth * 0.04),
                  borderRadius: screenWidth * 0.025,
                );
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Failed to delete address: $e',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                  margin: EdgeInsets.all(screenWidth * 0.04),
                  borderRadius: screenWidth * 0.025,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.02),
              ),
            ),
            child: Text(
              'Delete',
              style: TextStyle(fontSize: screenWidth * 0.04),
            ),
          ),
        ],
      ),
    );
  }
}
