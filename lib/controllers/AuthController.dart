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
  var currentUser = Rx<UserModel?>(null);
  var userData = Rxn<UserModel>();

  final FirebaseAuth auth = FirebaseAuth.instance;

  // Statistics
  var totalAnalysis = 0.obs;
  var credibilityScore = 0.obs;
  var savedArticlesCount = 0.obs;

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

        await loadUserProfile();
        await fetchUserData(user.uid);
        await loadUserStats();
      } else {
        isLoggedIn.value = false;
        userEmail.value = '';
        userName.value = '';
        userPhotoUrl.value = '';
        currentUser.value = null;
        userData.value = null;
        _resetStats();
      }
    });
  }

  void _resetStats() {
    totalAnalysis.value = 0;
    credibilityScore.value = 0;
    savedArticlesCount.value = 0;
  }

  Future<void> loadUserStats() async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        final stats = await _firestoreService.getUserStats(user.uid);
        totalAnalysis.value = stats['totalAnalysis'] ?? 0;
        credibilityScore.value = stats['credibilityScore'] ?? 0;
        savedArticlesCount.value = stats['savedArticles'] ?? 0;
      }
    } catch (e) {
      print('Error loading user stats: $e');
    }
  }

  Future<void> fetchUserData(String uid) async {
    try {
      final user = await _firestoreService.getUserData(uid);
      if (user != null) {
        userData.value = user;
        userName.value = user.name;
        userEmail.value = user.email;
        userPhotoUrl.value = user.photoUrl ?? '';
        currentUser.value = user;
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  Future<void> loadUserProfile() async {
    try {
      isLoading.value = true;
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final userDataFromFirestore = await _firestoreService.getUserData(user.uid);

        if (userDataFromFirestore != null) {
          currentUser.value = userDataFromFirestore;
          userName.value = userDataFromFirestore.name;
          userEmail.value = userDataFromFirestore.email;
          userPhotoUrl.value = userDataFromFirestore.photoUrl ?? '';
        } else {
          userName.value = user.displayName ?? user.email?.split('@')[0] ?? 'User';
          userEmail.value = user.email ?? '';
          userPhotoUrl.value = user.photoURL ?? '';
        }
      }
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn(String email, String password) async {
    isLoading.value = true;
    try {
      User? user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        await loadUserProfile();
        await loadUserStats();

        Get.snackbar(
          'Success',
          'Welcome back ${userName.value.split(' ')[0]}!',
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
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
        snackPosition: SnackPosition.TOP,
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
        await loadUserProfile();
        await loadUserStats();

        Get.snackbar(
          'Success',
          'Account created successfully! Welcome ${name.split(' ')[0]}!',
          backgroundColor: AppColors.success,
          colorText: AppColors.white,
          duration: const Duration(seconds: 2),
          snackPosition: SnackPosition.TOP,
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
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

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
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        _getErrorMessage(e),
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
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
      userPhotoUrl.value = '';
      currentUser.value = null;
      userData.value = null;
      _resetStats();

      Get.offAllNamed(AppRoutes.login);
      Get.snackbar(
        'Signed Out',
        'You have been signed out successfully',
        backgroundColor: AppColors.primary,
        colorText: AppColors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to sign out. Please try again.',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> updateUserProfile({String? name, String? phoneNumber, String? photoUrl}) async {
    isLoading.value = true;
    try {
      final currentUser = auth.currentUser;
      if (currentUser != null) {
        Map<String, dynamic> updateData = {};

        if (name != null && name.isNotEmpty) {
          await currentUser.updateDisplayName(name);
          updateData['name'] = name;
          userName.value = name;
        }
        if (phoneNumber != null && phoneNumber.isNotEmpty) {
          updateData['phoneNumber'] = phoneNumber;
        }
        if (photoUrl != null && photoUrl.isNotEmpty) {
          updateData['photoUrl'] = photoUrl;
          userPhotoUrl.value = photoUrl;
        }

        if (updateData.isNotEmpty) {
          await _firestoreService.updateUserData(currentUser.uid, updateData);
          await fetchUserData(currentUser.uid);

          Get.snackbar(
            'Success',
            'Profile updated successfully!',
            backgroundColor: AppColors.success,
            colorText: AppColors.white,
            snackPosition: SnackPosition.TOP,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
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
