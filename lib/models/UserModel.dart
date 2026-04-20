import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  String name;
  final String? photoUrl;
  final DateTime createdAt;
  DateTime lastLogin;
  final String userType;
  bool isActive;
  int totalAnalysis;
  int credibilityScore;
  List<String> savedArticles;
  Map<String, dynamic> preferences;
  Map<String, dynamic> stats;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    required this.createdAt,
    required this.lastLogin,
    required this.userType,
    this.isActive = true,
    this.totalAnalysis = 0,
    this.credibilityScore = 0,
    this.savedArticles = const [],
    this.preferences = const {
      'notifications': true,
      'darkMode': false,
      'language': 'en',
    },
    this.stats = const {
      'articlesAnalyzed': 0,
      'reportsSubmitted': 0,
      'accuracyScore': 0.0,
    },
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'createdAt': createdAt,
      'lastLogin': lastLogin,
      'userType': userType,
      'isActive': isActive,
      'totalAnalysis': totalAnalysis,
      'credibilityScore': credibilityScore,
      'savedArticles': savedArticles,
      'preferences': preferences,
      'stats': stats,
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      lastLogin: (map['lastLogin'] as Timestamp).toDate(),
      userType: map['userType'] ?? 'email',
      isActive: map['isActive'] ?? true,
      totalAnalysis: map['totalAnalysis'] ?? 0,
      credibilityScore: map['credibilityScore'] ?? 0,
      savedArticles: List<String>.from(map['savedArticles'] ?? []),
      preferences: Map<String, dynamic>.from(map['preferences'] ?? {}),
      stats: Map<String, dynamic>.from(map['stats'] ?? {}),
    );
  }
}