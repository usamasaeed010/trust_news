import 'package:get/get.dart';

import '../screens/Home/HomeScreen.dart';
import '../screens/auth/ForgotPasswordScreen.dart';
import '../screens/auth/LoginScreen.dart';
import '../screens/auth/SignupScreen.dart';
import '../screens/profile/EditProfileScreen.dart';
import '../screens/profile/ProfileScreen.dart';
import '../screens/splashOnBoarding/OnboardingScreen.dart';
import '../screens/splashOnBoarding/SplashScreen.dart';

class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const profile = '/profile'; // Add this
  static const editProfile = '/edit-profile'; // Add this

  static final routes = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: onboarding, page: () => const OnboardingScreen()),
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: signup, page: () => SignupScreen()),
    GetPage(name: forgotPassword, page: () => ForgotPasswordScreen()),
    GetPage(name: home, page: () => const HomeScreen()),
    GetPage(name: profile, page: () => ProfileScreen()), // Add this
    GetPage(name: editProfile, page: () => EditProfileScreen()), // Add this
  ];
}
