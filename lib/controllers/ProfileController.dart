import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/FirestoreService.dart';
import 'AuthController.dart';

class ProfileController extends GetxController with GetSingleTickerProviderStateMixin {
  final AuthController authController = Get.find<AuthController>();
  final FirestoreService firestoreService = FirestoreService();

  late AnimationController animationController;
  late Animation<double> animation;

  var userName = ''.obs;
  var userEmail = ''.obs;
  var userPhotoUrl = ''.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();

    // Initialize animation
    animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOutCubic,
    );
    animationController.forward();
  }

  Future<void> loadUserData() async {
    isLoading.value = true;

    // Get data from auth controller
    userName.value = authController.userName.value;
    userEmail.value = authController.userEmail.value;
    userPhotoUrl.value = authController.userPhotoUrl.value;

    // Fetch additional data from Firestore
    if (authController.userData.value != null) {
      final userData = authController.userData.value!;
      // Update any additional fields
    }

    isLoading.value = false;
  }

  String getInitials() {
    if (userName.value.isEmpty) return 'U';
    final names = userName.value.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return userName.value[0].toUpperCase();
  }

  Future<void> updateProfile({String? name, String? photoUrl}) async {
    isLoading.value = true;
    try {
      if (name != null) {
        userName.value = name;
        await authController.updateUserProfile(name: name);
      }
      if (photoUrl != null) {
        userPhotoUrl.value = photoUrl;
        await authController.updateUserProfile(photoUrl: photoUrl);
      }
      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}