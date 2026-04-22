import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/AuthController.dart';
import '../../controllers/ProfileController.dart';
import '../../utils/app_colors.dart';
import 'EditProfileScreen.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildProfileHeader(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildMenuItems(),
                  const SizedBox(height: 20),
                  _buildLogoutButton(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      iconTheme: const IconThemeData(color: AppColors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.secondary],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Profile Avatar
                GestureDetector(
                  // onTap: () => _showAvatarOptions(),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Obx(
                      () => CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        backgroundImage: controller.userPhotoUrl.value.isNotEmpty
                            ? NetworkImage(controller.userPhotoUrl.value)
                            : null,
                        child: controller.userPhotoUrl.value.isEmpty
                            ? Text(
                                controller.getInitials(),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // User Name
                Obx(
                  () => Text(
                    controller.userName.value.isNotEmpty ? controller.userName.value : 'User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // User Email
                Obx(
                  () => Text(
                    controller.userEmail.value.isNotEmpty
                        ? controller.userEmail.value
                        : 'email@example.com',
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 8),

                // Edit Profile Button
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    final List<MenuItem> menuItems = [
      MenuItem(
        icon: Icons.edit_note,
        title: 'Edit Profile',
        subtitle: 'Update your personal information',
        color: AppColors.primary,
        onTap: () => Get.to(() => EditProfileScreen()),
      ),
    ];

    return Column(
      children: List.generate(menuItems.length, (index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            onTap: menuItems[index].onTap,
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: menuItems[index].color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(menuItems[index].icon, color: menuItems[index].color, size: 22),
            ),
            title: Text(
              menuItems[index].title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              menuItems[index].subtitle,
              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textLight),
          ),
        );
      }),
    );
  }

  Widget _buildLogoutButton() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        onTap: _showLogoutDialog,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.logout, color: AppColors.error, size: 22),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error, fontSize: 16),
        ),
        subtitle: const Text(
          'Logout from your account',
          style: TextStyle(fontSize: 13, color: AppColors.textLight),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.error),
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textLight)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.find<AuthController>().signOut();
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

  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('About'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.verified, size: 50, color: AppColors.primary),
            SizedBox(height: 10),
            Text('Fake News Detector', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('Version 1.0.0'),
            SizedBox(height: 10),
            Text(
              'Separate facts from fiction with AI-powered analysis',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Get.back(), child: const Text('Close'))],
      ),
    );
  }

  void _navigateToHistory() {
    Get.toNamed('/history');
  }

  void _navigateToSaved() {
    Get.snackbar(
      'Saved Articles',
      'Coming soon!',
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }

  void _navigateToSupport() {
    Get.snackbar(
      'Help & Support',
      'Contact us at support@fakenewsdetector.com',
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}

class MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}
