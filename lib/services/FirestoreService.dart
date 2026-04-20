import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/UserModel.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection references
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _analysisCollection => _firestore.collection('analysis_history');
  CollectionReference get _savedArticlesCollection => _firestore.collection('saved_articles');

  // Save user data to Firestore
  Future<void> saveUserData(UserModel user) async {
    try {
      await _usersCollection.doc(user.uid).set(user.toMap());
      print('✅ User data saved successfully for UID: ${user.uid}');
    } catch (e) {
      print('❌ Failed to save user data: $e');
      throw Exception('Failed to save user data: $e');
    }
  }

  // Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();

      if (doc.exists) {
        print('✅ User data retrieved for UID: $uid');
        return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      print('⚠️ No user data found for UID: $uid');
      return null;
    } catch (e) {
      print('❌ Failed to get user data: $e');
      throw Exception('Failed to get user data: $e');
    }
  }

  // Update user data
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _usersCollection.doc(uid).update(data);
      print('✅ User data updated for UID: $uid');
    } catch (e) {
      print('❌ Failed to update user data: $e');
      throw Exception('Failed to update user data: $e');
    }
  }

  // Update last login time
  Future<void> updateLastLogin(String uid) async {
    try {
      await _usersCollection.doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
      print('✅ Last login updated for UID: $uid');
    } catch (e) {
      print('❌ Failed to update last login: $e');
      throw Exception('Failed to update last login: $e');
    }
  }

  // Check if user exists in Firestore
  Future<bool> userExists(String uid) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();
      return doc.exists;
    } catch (e) {
      print('❌ Error checking user existence: $e');
      return false;
    }
  }

  // Create or update user on sign in/up - ENHANCED VERSION
  Future<void> createOrUpdateUser(User firebaseUser, {String? name, String? photoUrl, String userType = 'email'}) async {
    try {
      bool exists = await userExists(firebaseUser.uid);

      if (!exists) {
        // Create new user document with complete data
        UserModel newUser = UserModel(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: name ?? firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'User',
          photoUrl: photoUrl ?? firebaseUser.photoURL,
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          userType: userType,
        );

        // Add additional fields for better user management
        final userData = newUser.toMap();
        userData.addAll({
          'isActive': true,
          'emailVerified': firebaseUser.emailVerified,
          'totalAnalysis': 0,
          'credibilityScore': 0,
          'savedArticles': [],
          'preferences': {
            'notifications': true,
            'darkMode': false,
            'language': 'en',
          },
          'stats': {
            'articlesAnalyzed': 0,
            'reportsSubmitted': 0,
            'accuracyScore': 0.0,
          }
        });

        await _usersCollection.doc(firebaseUser.uid).set(userData);
        print('✅ New user created in Firestore: ${firebaseUser.uid}');
      } else {
        // Update last login for existing user
        await updateLastLogin(firebaseUser.uid);

        // Also update any changed profile info
        Map<String, dynamic> updates = {};
        if (name != null && name.isNotEmpty) {
          updates['name'] = name;
        }
        if (photoUrl != null && photoUrl.isNotEmpty) {
          updates['photoUrl'] = photoUrl;
        }
        updates['lastLogin'] = FieldValue.serverTimestamp();

        if (updates.isNotEmpty) {
          await _usersCollection.doc(firebaseUser.uid).update(updates);
          print('✅ Existing user updated in Firestore: ${firebaseUser.uid}');
        }
      }
    } catch (e) {
      print('❌ Failed to create/update user: $e');
      throw Exception('Failed to create/update user: $e');
    }
  }

  // Save analysis history
  Future<void> saveAnalysis(String userId, Map<String, dynamic> analysisData) async {
    try {
      await _analysisCollection.add({
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
        ...analysisData,
      });

      // Update total analysis count
      await _usersCollection.doc(userId).update({
        'totalAnalysis': FieldValue.increment(1),
        'stats.articlesAnalyzed': FieldValue.increment(1),
      });
      print('✅ Analysis saved for user: $userId');
    } catch (e) {
      print('❌ Failed to save analysis: $e');
      throw Exception('Failed to save analysis: $e');
    }
  }

  // Get user's analysis history
  Stream<QuerySnapshot> getUserAnalysisHistory(String userId) {
    return _analysisCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Save article for later
  Future<void> saveArticle(String userId, String articleId, Map<String, dynamic> articleData) async {
    try {
      await _savedArticlesCollection.doc(articleId).set({
        'userId': userId,
        'articleId': articleId,
        'savedAt': FieldValue.serverTimestamp(),
        ...articleData,
      });

      // Add to user's saved articles list
      await _usersCollection.doc(userId).update({
        'savedArticles': FieldValue.arrayUnion([articleId]),
      });
      print('✅ Article saved for user: $userId');
    } catch (e) {
      print('❌ Failed to save article: $e');
      throw Exception('Failed to save article: $e');
    }
  }

  // Remove saved article
  Future<void> removeSavedArticle(String userId, String articleId) async {
    try {
      await _savedArticlesCollection.doc(articleId).delete();

      // Remove from user's saved articles list
      await _usersCollection.doc(userId).update({
        'savedArticles': FieldValue.arrayRemove([articleId]),
      });
      print('✅ Article removed for user: $userId');
    } catch (e) {
      print('❌ Failed to remove saved article: $e');
      throw Exception('Failed to remove saved article: $e');
    }
  }

  // Get user's saved articles
  Stream<QuerySnapshot> getUserSavedArticles(String userId) {
    return _savedArticlesCollection
        .where('userId', isEqualTo: userId)
        .orderBy('savedAt', descending: true)
        .snapshots();
  }

  // Update user credibility score
  Future<void> updateCredibilityScore(String userId, int score) async {
    try {
      await _usersCollection.doc(userId).update({
        'credibilityScore': score,
        'stats.accuracyScore': score / 100.0, // Assuming score is out of 100
      });
      print('✅ Credibility score updated for user: $userId');
    } catch (e) {
      print('❌ Failed to update credibility score: $e');
      throw Exception('Failed to update credibility score: $e');
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return {
          'totalAnalysis': doc.get('totalAnalysis') ?? 0,
          'credibilityScore': doc.get('credibilityScore') ?? 0,
          'savedArticles': doc.get('savedArticles')?.length ?? 0,
          'stats': doc.get('stats') ?? {},
        };
      }
      return {};
    } catch (e) {
      print('❌ Failed to get user stats: $e');
      throw Exception('Failed to get user stats: $e');
    }
  }

  // Delete user account and all associated data
  Future<void> deleteUserAccount(String userId) async {
    try {
      // Delete user document
      await _usersCollection.doc(userId).delete();

      // Delete all analysis history
      final analysisSnapshot = await _analysisCollection.where('userId', isEqualTo: userId).get();
      for (var doc in analysisSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete all saved articles
      final savedArticlesSnapshot = await _savedArticlesCollection.where('userId', isEqualTo: userId).get();
      for (var doc in savedArticlesSnapshot.docs) {
        await doc.reference.delete();
      }

      print('✅ User account deleted: $userId');
    } catch (e) {
      print('❌ Failed to delete user account: $e');
      throw Exception('Failed to delete user account: $e');
    }
  }
}