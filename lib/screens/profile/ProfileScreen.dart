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
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildStatsCards(),
                  const SizedBox(height: 24),
                  _buildMenuItems(),
                  const SizedBox(height: 24),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Fixed Profile Header
  Widget _buildProfileHeader() {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white, // This sets the back icon and text color
      iconTheme: const IconThemeData(color: AppColors.white), // Back icon color
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final isExpanded = constraints.biggest.height > 200;
          return FlexibleSpaceBar(
            title: AnimatedOpacity(
              opacity: isExpanded ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Obx(() => Text(
                controller.userName.value.isNotEmpty ? controller.userName.value : 'User',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              )),
            ),
            centerTitle: true,
            background: _buildProfileBackground(),
          );
        },
      ),

    );
  }

  Widget _buildProfileBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Fixed Avatar Animation - Removed TweenAnimationBuilder that was causing issues
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              child: GestureDetector(
                onTap: () => _showAvatarOptions(),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accent,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Obx(() => CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.white,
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
                  )),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Fixed Name with FadeTransition
            FadeTransition(
              opacity: controller.animation,
              child: Obx(() => Text(
                controller.userName.value.isNotEmpty ? controller.userName.value : 'User',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              )),
            ),
            const SizedBox(height: 4),
            // Fixed Email with FadeTransition
            FadeTransition(
              opacity: controller.animation,
              child: Obx(() => Text(
                controller.userEmail.value.isNotEmpty ? controller.userEmail.value : 'email@example.com',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.white,
                ),
              )),
            ),
            const SizedBox(height: 12),
            // Edit Profile Button
            FadeTransition(
              opacity: controller.animation,
              child: OutlinedButton(
                onPressed: () => Get.to(() => EditProfileScreen()),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.white),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                ),
                child: const Text(
                  'Edit Profile',
                  style: TextStyle(color: AppColors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fixed Stats Cards - Removed problematic TweenAnimationBuilder
  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            child: _buildStatCard(
              icon: Icons.analytics_outlined,
              title: 'Total Analysis',
              value: '156',
              color: AppColors.primary,
              onTap: () {},
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            child: _buildStatCard(
              icon: Icons.verified_outlined,
              title: 'Credibility',
              value: '92%',
              color: AppColors.success,
              onTap: () {},
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            child: _buildStatCard(
              icon: Icons.bookmark_outlined,
              title: 'Saved',
              value: '24',
              color: AppColors.accent,
              onTap: () {},
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Fixed Menu Items - Using AnimatedContainer instead of TweenAnimationBuilder
  Widget _buildMenuItems() {
    final List<MenuItem> menuItems = [
      MenuItem(
        icon: Icons.history,
        title: 'Analysis History',
        subtitle: 'View your news analysis history',
        color: AppColors.primary,
        onTap: () => _navigateToHistory(),
      ),
      MenuItem(
        icon: Icons.bookmark,
        title: 'Saved Articles',
        subtitle: 'Articles you saved for later',
        color: AppColors.secondary,
        onTap: () => _navigateToSaved(),
      ),
      MenuItem(
        icon: Icons.insights,
        title: 'Statistics',
        subtitle: 'Your activity insights',
        color: AppColors.accent,
        onTap: () => _navigateToStatistics(),
      ),
      MenuItem(
        icon: Icons.notifications,
        title: 'Notifications',
        subtitle: 'Manage your alerts',
        color: AppColors.warning,
        onTap: () => _navigateToNotifications(),
      ),
      MenuItem(
        icon: Icons.security,
        title: 'Privacy & Security',
        subtitle: 'Account security settings',
        color: AppColors.textDark,
        onTap: () => _navigateToSecurity(),
      ),
      MenuItem(
        icon: Icons.help,
        title: 'Help & Support',
        subtitle: 'FAQs and contact support',
        color: AppColors.textLight,
        onTap: () => _navigateToSupport(),
      ),
    ];

    return Column(
      children: List.generate(menuItems.length, (index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 300 + (index * 100)),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, 0, 0),
          child: _buildMenuItem(menuItems[index]),
        );
      }),
    );
  }

  Widget _buildMenuItem(MenuItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: item.onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: item.color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(item.icon, color: item.color),
        ),
        title: Text(
          item.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Text(
          item.subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textLight,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: AppColors.textLight,
        ),
      ),
    );
  }



  void _showAvatarOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Change Profile Picture',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAvatarOption(Icons.camera_alt, 'Camera', () {}),
                _buildAvatarOption(Icons.photo_library, 'Gallery', () {}),
                _buildAvatarOption(Icons.delete, 'Remove', () {}),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOption(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Icon(icon, color: AppColors.primary, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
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
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.find<AuthController>().signOut();
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToHistory() {}
  void _navigateToSaved() {}
  void _navigateToStatistics() {}
  void _navigateToNotifications() {}
  void _navigateToSecurity() {}
  void _navigateToSupport() {}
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