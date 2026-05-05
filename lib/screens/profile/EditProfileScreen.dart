import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/ProfileController.dart';
import '../../utils/app_colors.dart';

class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key});

  final ProfileController controller = Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController());
  final TextEditingController nameController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    nameController.text = controller.userName.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Get.back(),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text(
              'Save',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              _buildProfileImage(),
              const SizedBox(height: 30),
              _buildTextField(),
              const SizedBox(height: 30),
              _buildInfoSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return GestureDetector(
      // onTap: () => _showImagePickerOptions(),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Obx(
            () => CircleAvatar(
              radius: 70,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: controller.userPhotoUrl.value.isNotEmpty
                  ? NetworkImage(controller.userPhotoUrl.value)
                  : null,
              child: controller.userPhotoUrl.value.isEmpty
                  ? Text(
                      controller.getInitials(),
                      style: const TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.all(8),
          //   decoration: BoxDecoration(
          //     color: AppColors.primary,
          //     shape: BoxShape.circle,
          //     border: Border.all(color: AppColors.white, width: 2),
          //   ),
          //   child: const Icon(Icons.camera_alt, color: AppColors.white, size: 20),
          // ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return TextFormField(
      controller: nameController,
      decoration: InputDecoration(
        labelText: 'Full Name',
        hintText: 'Enter your full name',
        prefixIcon: const Icon(Icons.person_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: AppColors.white,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your name';
        }
        return null;
      },
    );
  }

  Widget _buildInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.email_outlined, color: AppColors.primary),
            title: const Text('Email Address'),
            subtitle: Obx(() => Text(controller.userEmail.value)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppColors.primary),
            title: const Text('Member Since'),
            subtitle: Obx(
              () => Text(
                controller.authController.userData.value?.createdAt.toString().split(' ')[0] ??
                    '2024',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePickerOptions() {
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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOption(Icons.camera_alt, 'Camera', () {}),
                _buildOption(Icons.photo_library, 'Gallery', () {}),
                _buildOption(Icons.delete, 'Remove', () {
                  controller.updateProfile(photoUrl: '');
                  Get.back();
                }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: IconButton(
            icon: Icon(icon, color: AppColors.primary),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _saveProfile() {
    if (formKey.currentState!.validate()) {
      controller.updateProfile(name: nameController.text);
      Get.back();
    }
  }
}
