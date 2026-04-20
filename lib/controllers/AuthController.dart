import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/UserModel.dart';
import '../routes/app_route.dart';
import '../services/AuthService.dart';
import '../services/FirestoreService.dart';
import '../utils/app_colors.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  var isLoading = false.obs;
  var isLoggedIn = false.obs;
  var userEmail = ''.obs;
  var userName = ''.obs;
  var userPhotoUrl = ''.obs;
  var userData = Rxn<UserModel>(); // Observable user data

  final FirebaseAuth auth = FirebaseAuth.instance;

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();

  }

  void _checkAuthStatus() {
    auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        isLoggedIn.value = true;
        userEmail.value = user.email ?? '';
        userName.value = user.displayName ?? '';
        userPhotoUrl.value = user.photoURL ?? '';

        // Fetch full user data from Firestore
        await fetchUserData(user.uid);
      } else {
        isLoggedIn.value = false;
        userEmail.value = '';
        userName.value = '';
      }
    });
  }

  // Fetch user data from Firestore
  Future<void> fetchUserData(String uid) async {
    try {
      final user = await _firestoreService.getUserData(uid);
      if (user != null) {
        userData.value = user;
        userName.value = user.name;
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  Future<void> signIn(String email, String password) async {
    isLoading.value = true;
    try {
      User? user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        Get.snackbar(
          'Success',
          'Welcome back ${userData.value?.name ?? user.displayName?.split(' ')[0] ?? 'User'}!',
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
          duration: const Duration(seconds: 2),
        );
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        _getErrorMessage(e),
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    isLoading.value = true;
    try {
      User? user = await _authService.signUpWithEmail(email, password, name);
      if (user != null) {
        Get.snackbar(
          'Success',
          'Account created successfully! Welcome ${name}!',
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
          duration: const Duration(seconds: 2),
        );
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        _getErrorMessage(e),
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }
  //
  // // Google Sign-In Method
  // Future<void> signInWithGoogle() async {
  //   isLoading.value = true;
  //   try {
  //     User? user = await _authService.signInWithGoogle();
  //     if (user != null) {
  //       Get.snackbar(
  //         'Success',
  //         'Welcome ${user.displayName?.split(' ')[0] ?? 'User'}!',
  //         backgroundColor: AppColors.success,
  //         colorText: AppColors.white,
  //         duration: const Duration(seconds: 2),
  //       );
  //       Get.offAllNamed(AppRoutes.home);
  //     }
  //   } catch (e) {
  //     Get.snackbar(
  //       'Error',
  //       _getErrorMessage(e),
  //       backgroundColor: AppColors.error,
  //       colorText: AppColors.white,
  //       duration: const Duration(seconds: 3),
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void> resetPassword(String email) async {
    isLoading.value = true;
    try {
      await _authService.resetPassword(email);
      Get.back();
      Get.snackbar(
        'Success',
        'Password reset email sent! Check your inbox.',
        backgroundColor: AppColors.success,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        _getErrorMessage(e),
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      isLoggedIn.value = false;
      userEmail.value = '';
      userName.value = '';
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar(
        'Signed Out',
        'You have been signed out successfully',
        backgroundColor: AppColors.primary,
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to sign out. Please try again.',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? name,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    isLoading.value = true;
    try {
      final currentUser = auth.currentUser;
      if (currentUser != null) {
        Map<String, dynamic> updateData = {};

        if (name != null) {
          await currentUser.updateDisplayName(name);
          updateData['name'] = name;
        }
        if (phoneNumber != null) updateData['phoneNumber'] = phoneNumber;
        if (photoUrl != null) updateData['photoUrl'] = photoUrl;

        if (updateData.isNotEmpty) {
          await _firestoreService.updateUserData(currentUser.uid, updateData);
          await fetchUserData(currentUser.uid);

          Get.snackbar(
            'Success',
            'Profile updated successfully!',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this email.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Please check your connection.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using different sign-in method.';
        default:
          return error.message ?? 'An error occurred. Please try again.';
      }
    }
    return error.toString();
  }
}