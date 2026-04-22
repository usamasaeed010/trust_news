import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/AuthController.dart';
import '../../utils/app_colors.dart';
import '../profile/ProfileScreen.dart';
import 'HomeWidget.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Fake News Detector',
          style: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        actions: [
          // Profile Icon Button
          Obx(
            () => IconButton(
              icon: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: ClipOval(
                  child: authController.userPhotoUrl.value.isNotEmpty
                      ? Image.network(
                          authController.userPhotoUrl.value,
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.person, size: 26, color: AppColors.primary);
                          },
                        )
                      : const Icon(Icons.person, size: 26, color: AppColors.primary),
                ),
              ),
              onPressed: () {
                Get.to(() => const ProfileScreen());
              },
              tooltip: 'Profile',
            ),
          ),

          // Notifications Icon

          // Logout Icon
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: () {
              _showLogoutDialog();
            },
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: const HomeScreenWidget(),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textLight)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              authController.signOut();
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
