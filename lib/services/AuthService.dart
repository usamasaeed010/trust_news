import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/UserModel.dart';
import 'FirestoreService.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  // Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      print('🟡 Attempting sign in with email: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login in Firestore
      if (userCredential.user != null) {
        await _firestoreService.updateLastLogin(userCredential.user!.uid);
        print('✅ Sign in successful for: ${userCredential.user!.email}');
      }

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth error: ${e.code} - ${e.message}');
      throw e;
    } catch (e) {
      print('❌ Sign in error: $e');
      throw Exception('Failed to sign in: $e');
    }
  }

  // Sign up with email and password - ENHANCED
  Future<User?> signUpWithEmail(String email, String password, String name) async {
    try {
      print('🟡 Attempting sign up for email: $email');

      // Create user in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User creation failed');
      }

      // Update user profile with name
      await userCredential.user!.updateDisplayName(name);
      await userCredential.user!.reload();

      print('✅ User created in Firebase Auth: ${userCredential.user!.uid}');

      // Save complete user data to Firestore
      await _firestoreService.createOrUpdateUser(
        userCredential.user!,
        name: name,
        userType: 'email',
      );

      // Verify data was saved
      final savedUser = await _firestoreService.getUserData(userCredential.user!.uid);
      if (savedUser != null) {
        print('✅ User data verified in Firestore: ${savedUser.name}');
      } else {
        print('⚠️ Warning: Could not verify user data in Firestore');
      }

      // Get updated user
      final updatedUser = _auth.currentUser;
      return updatedUser;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth error during sign up: ${e.code} - ${e.message}');
      throw e;
    } catch (e) {
      print('❌ Sign up error: $e');
      throw Exception('Failed to sign up: $e');
    }
  }

  // // Sign in with Google - ENHANCED
  // Future<User?> signInWithGoogle() async {
  //   try {
  //     print('🟡 Attempting Google Sign In');
  //
  //     final GoogleSignIn googleSignIn = GoogleSignIn.instance;
  //     await googleSignIn.initialize(clientId: null);
  //
  //     final GoogleSignInAccount? googleUser = await googleSignIn.authenticate();
  //
  //     if (googleUser == null) {
  //       print('⚠️ Google Sign In cancelled by user');
  //       return null;
  //     }
  //
  //     // Get auth details
  //     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  //
  //     // // Firebase credential
  //     // final credential = GoogleAuthProvider.credential(
  //     //   idToken: googleAuth.idToken,
  //     //   accessToken: googleAuth.accessToken,
  //     // );
  //     //
  //     // // Sign in to Firebase
  //     // final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
  //     // final user = userCredential.user;
  //
  //     // if (user != null) {
  //     //   print('✅ Google Sign In successful: ${user.email}');
  //     //
  //     //   // Save or update user data in Firestore
  //     //   await _firestoreService.createOrUpdateUser(
  //     //     user,
  //     //     name: googleUser.displayName,
  //     //     photoUrl: googleUser.photoUrl,
  //     //     userType: 'google',
  //     //   );
  //
  //       // Verify data was saved
  //       final savedUser = await _firestoreService.getUserData(user.uid);
  //       if (savedUser != null) {
  //         print('✅ User data verified in Firestore for Google user');
  //       }
  //
  //       // Profile sync
  //       if (user.displayName == null && googleUser.displayName != null) {
  //         await user.updateDisplayName(googleUser.displayName);
  //         await user.updatePhotoURL(googleUser.photoUrl);
  //         await user.reload();
  //       }
  //     }
  //
  //     return FirebaseAuth.instance.currentUser;
  //   } catch (e) {
  //     print('❌ Google Sign-In failed: $e');
  //     throw Exception("Google Sign-In failed: $e");
  //   }
  // }


  // Disconnect from Google
  Future<void> disconnectFromGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.disconnect();
      print('✅ Disconnected from Google');
    } catch (e) {
      print('❌ Error disconnecting from Google: $e');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      print('❌ Password reset error: ${e.code}');
      throw e;
    } catch (e) {
      print('❌ Failed to send reset email: $e');
      throw Exception('Failed to send reset email: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.signOut();
      await _auth.signOut();
      print('✅ User signed out successfully');
    } catch (e) {
      print('❌ Sign out error: $e');
      throw Exception('Failed to sign out: $e');
    }
  }

  // Get current user data from Firestore
  Future<UserModel?> getCurrentUserData() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        return await _firestoreService.getUserData(currentUser.uid);
      }
      return null;
    } catch (e) {
      print('❌ Error getting current user data: $e');
      return null;
    }
  }

  // Helper method to handle Firebase Auth errors
  FirebaseAuthException _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return FirebaseAuthException(
          code: e.code,
          message: 'An account already exists with the same email address but different sign-in credentials.',
        );
      case 'credential-already-in-use':
        return FirebaseAuthException(
          code: e.code,
          message: 'This credential is already associated with a different user account.',
        );
      default:
        return e;
    }
  }
}