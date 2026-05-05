import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../Api/api_model/analysis_response.dart';
import '../local/analysis_storage_service.dart';
import '../repo/news_repository.dart';
import '../services/FirestoreService.dart';
import '../controllers/AuthController.dart';

class NewsAnalysisController extends GetxController {
  final NewsRepository _repository = NewsRepository();
  final AnalysisStorageService _storageService = AnalysisStorageService();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();

  // States
  var isLoading = false.obs;
  var analysisResult = Rxn<AnalysisResponse>();
  var errorMessage = ''.obs;
  var selectedImagePath = ''.obs;
  var selectedVideoPath = ''.obs;
  var selectedFileName = ''.obs;

  // Add history list
  var historyList = <Map<String, dynamic>>[].obs;

  // Flag to prevent duplicate analysis
  var isAnalyzing = false;

  // Controllers
  final TextEditingController textController = TextEditingController();
  final TextEditingController urlController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  @override
  void onClose() {
    textController.dispose();
    urlController.dispose();
    super.onClose();
  }

  // Load history from storage
  void loadHistory() {
    historyList.value = _storageService.getHistoryList();
  }

  // Refresh history
  Future<void> refreshHistory() async {
    loadHistory();
  }

  // Analyze Text
  Future<void> analyzeText() async {
    if (isAnalyzing) {
      print('Analysis already in progress, skipping...');
      return;
    }

    if (textController.text.trim().isEmpty) {
      _showError('Please enter some text to analyze');
      return;
    }

    isAnalyzing = true;
    await _performAnalysis(
      () async => await _repository.analyzeText(textController.text.trim()),
      'text',
      textController.text.trim(),
    );
    isAnalyzing = false;
  }

  // Pick and Analyze Image
  Future<void> pickImage() async {
    if (isAnalyzing) {
      print('Analysis already in progress, skipping...');
      return;
    }

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      selectedImagePath.value = image.path;
      selectedFileName.value = image.name;
      isAnalyzing = true;
      await _performAnalysis(
        () async => await _repository.analyzeImage(image.path),
        'image',
        image.name,
      );
      isAnalyzing = false;
    }
  }

  // Pick and Analyze Video
  Future<void> pickVideo() async {
    if (isAnalyzing) {
      print('Analysis already in progress, skipping...');
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );

    if (result != null) {
      selectedVideoPath.value = result.files.single.path!;
      selectedFileName.value = result.files.single.name;
      isAnalyzing = true;
      await _performAnalysis(
        () async => await _repository.analyzeVideo(result.files.single.path!),
        'video',
        result.files.single.name,
      );
      isAnalyzing = false;
    }
  }

  // Analyze URL
  Future<void> analyzeUrl() async {
    if (isAnalyzing) {
      print('Analysis already in progress, skipping...');
      return;
    }

    if (urlController.text.trim().isEmpty) {
      _showError('Please enter a URL to analyze');
      return;
    }

    if (!_isValidUrl(urlController.text.trim())) {
      _showError('Please enter a valid URL');
      return;
    }

    isAnalyzing = true;
    await _performAnalysis(
      () async => await _repository.analyzeUrl(urlController.text.trim()),
      'url',
      urlController.text.trim(),
    );
    isAnalyzing = false;
  }

  // Generic analysis method with storage and Firebase update
  Future<void> _performAnalysis(
    Future<AnalysisResponse> Function() analysisFn,
    String inputType,
    String inputValue,
  ) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await analysisFn();
      if (result.success) {
        analysisResult.value = result;
        _showSuccess(result);

        // Run post-analysis persistence in background so UI/result screen is instant.
        unawaited(_runPostAnalysisTasks(result, inputType, inputValue));
      } else {
        _showError('Analysis failed');
      }
    } catch (e) {
      errorMessage.value = e.toString();
      _showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _runPostAnalysisTasks(
    AnalysisResponse result,
    String inputType,
    String inputValue,
  ) async {
    try {
      await _storageService.saveAnalysis(result, inputType, inputValue);
      loadHistory();
    } catch (e) {
      print('Error saving local analysis: $e');
    }

    try {
      await _updateUserStats(result);
    } catch (e) {
      print('Error updating user stats: $e');
    }

    try {
      await _saveAnalysisToFirestore(result, inputType, inputValue);
    } catch (e) {
      print('Error saving to Firestore: $e');
    }

    try {
      await Future.wait([
        _authController.loadUserProfile(),
        _authController.loadUserStats(),
      ]);
    } catch (e) {
      print('Error refreshing profile/stats: $e');
    }
  }

  // Update user stats in Firebase
  Future<void> _updateUserStats(AnalysisResponse result) async {
    try {
      final currentUser = _authController.auth.currentUser;
      if (currentUser != null) {
        final uid = currentUser.uid;

        // Get current user data
        final userData = await _firestoreService.getUserData(uid);

        if (userData != null) {
          // Calculate new credibility score based on analysis
          int newCredibilityScore = _calculateCredibilityScore(
            userData.credibilityScore,
            result,
          );

          // Update user stats - only increment once
          await _firestoreService.updateUserData(uid, {
            'totalAnalysis': FieldValue.increment(1),
            'credibilityScore': newCredibilityScore,
            'stats.articlesAnalyzed': FieldValue.increment(1),
            'stats.accuracyScore': _calculateAccuracyScore(
              userData.stats,
              result,
            ),
            'lastAnalysisAt': FieldValue.serverTimestamp(),
          });

          print(
            'User stats updated successfully. New total: ${userData.totalAnalysis + 1}',
          );
        }
      }
    } catch (e) {
      print('Error updating user stats: $e');
    }
  }

  // Calculate credibility score based on analysis results
  int _calculateCredibilityScore(int currentScore, AnalysisResponse result) {
    int adjustment = 0;

    if (result.verdict.toUpperCase().contains('REAL')) {
      if (result.confidence == 'HIGH')
        adjustment = 10;
      else if (result.confidence == 'MEDIUM')
        adjustment = 5;
      else
        adjustment = 2;
    } else if (result.verdict.toUpperCase().contains('FAKE')) {
      if (result.confidence == 'HIGH')
        adjustment = -5;
      else if (result.confidence == 'MEDIUM')
        adjustment = -3;
      else
        adjustment = -1;
    }

    int newScore = currentScore + adjustment;
    newScore = newScore.clamp(0, 100);
    return newScore;
  }

  // Calculate accuracy score
  double _calculateAccuracyScore(
    Map<String, dynamic> currentStats,
    AnalysisResponse result,
  ) {
    double currentAccuracy = (currentStats['accuracyScore'] ?? 0.0).toDouble();
    int totalAnalyses = (currentStats['articlesAnalyzed'] ?? 0) + 1;

    double newAccuracy = currentAccuracy;

    if (result.verdict.toUpperCase().contains('REAL') &&
        result.confidence == 'HIGH') {
      newAccuracy =
          ((currentAccuracy * (totalAnalyses - 1)) + 100) / totalAnalyses;
    } else if (result.verdict.toUpperCase().contains('FAKE') &&
        result.confidence == 'HIGH') {
      newAccuracy =
          ((currentAccuracy * (totalAnalyses - 1)) + 90) / totalAnalyses;
    } else {
      newAccuracy =
          ((currentAccuracy * (totalAnalyses - 1)) + 70) / totalAnalyses;
    }

    return newAccuracy.roundToDouble();
  }

  // Save analysis to Firestore
  Future<void> _saveAnalysisToFirestore(
    AnalysisResponse result,
    String inputType,
    String inputValue,
  ) async {
    try {
      final currentUser = _authController.auth.currentUser;
      if (currentUser != null) {
        final analysisData = {
          'userId': currentUser.uid,
          'timestamp': FieldValue.serverTimestamp(),
          'inputType': inputType,
          'inputValue': inputValue,
          'verdict': result.verdict,
          'confidence': result.confidence,
          'confidenceScore': result.confidenceScore,
          'credibilityScore': result.verdict.toUpperCase().contains('REAL')
              ? result.realPercentage
              : result.fakePercentage,
          'title': inputType == 'text'
              ? (inputValue.length > 50
                    ? '${inputValue.substring(0, 50)}...'
                    : inputValue)
              : '${result.verdict.toUpperCase()} Analysis',
          'summary': result.summary,
          'explanation': result.redFlags.isNotEmpty
              ? 'Red Flags: ${result.redFlags.join(', ')}'
              : 'No significant red flags detected.',
          'source': inputType == 'url' ? inputValue : 'User Input',
          'fakePercentage': result.fakePercentage,
          'realPercentage': result.realPercentage,
          'trustworthySignals': result.trustworthySignals,
          'redFlags': result.redFlags,
        };

        await _firestoreService.saveAnalysis(currentUser.uid, analysisData);
        print('Analysis saved to Firestore successfully');
      }
    } catch (e) {
      print('Error saving analysis to Firestore: $e');
    }
  }

  // Delete history item
  Future<void> deleteHistoryItem(String id) async {
    try {
      await _storageService.deleteHistoryItem(id);
      loadHistory();
      Get.snackbar(
        'Success',
        'History item deleted',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete history item',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Clear all history
  Future<void> clearAllHistory() async {
    bool? confirm = await Get.dialog(
      AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all history?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _storageService.clearAllHistory();
        loadHistory();
        Get.snackbar(
          'Success',
          'All history cleared',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to clear history',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  // Clear results
  void clearResults() {
    analysisResult.value = null;
    errorMessage.value = '';
  }

  // Reset all
  void reset() {
    clearResults();
    textController.clear();
    urlController.clear();
    selectedImagePath.value = '';
    selectedVideoPath.value = '';
    selectedFileName.value = '';
    isAnalyzing = false;
  }

  // Helper methods
  bool _isValidUrl(String url) {
    final urlRegex = RegExp(
      r'^(http:\/\/www\.|https:\/\/www\.|http:\/\/|https:\/\/)?[a-z0-9]+([\-\.]{1}[a-z0-9]+)*\.[a-z]{2,5}(:[0-9]{1,5})?(\/.*)?$',
      caseSensitive: false,
    );
    return urlRegex.hasMatch(url);
  }

  void _showSuccess(AnalysisResponse result) {
    Get.snackbar(
      'Analysis Complete',
      result.verdict,
      backgroundColor: getVerdictColor(result.verdict),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      icon: Icon(getVerdictIcon(result.verdict), color: Colors.white),
      snackPosition: SnackPosition.TOP,
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Analysis Failed',
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error, color: Colors.white),
      snackPosition: SnackPosition.TOP,
    );
  }

  // ==================== UI Helper Methods ====================

  IconData getConfidenceIcon(String confidence) {
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        return Icons.verified_rounded;
      case 'MEDIUM':
        return Icons.check_circle_outline_rounded;
      case 'LOW':
        return Icons.warning_amber_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  String getConfidenceText(String confidence) {
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        return 'High Confidence';
      case 'MEDIUM':
        return 'Medium Confidence';
      case 'LOW':
        return 'Low Confidence';
      default:
        return confidence;
    }
  }

  Color getConfidenceColor(String confidence) {
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        return Colors.green;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  LinearGradient getVerdictGradient(String verdict) {
    if (verdict.toUpperCase().contains('FAKE')) {
      return const LinearGradient(
        colors: [Color(0xFFff6b6b), Color(0xFFee5a24)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (verdict.toUpperCase().contains('REAL')) {
      return const LinearGradient(
        colors: [Color(0xFF00b894), Color(0xFF55efc4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      return const LinearGradient(
        colors: [Color(0xFFfdcb6e), Color(0xFFf39c12)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }

  IconData getVerdictIcon(String verdict) {
    if (verdict.toUpperCase().contains('FAKE')) {
      return Icons.warning_amber_rounded;
    } else if (verdict.toUpperCase().contains('REAL')) {
      return Icons.verified_rounded;
    } else {
      return Icons.help_outline_rounded;
    }
  }

  Color getVerdictColor(String verdict) {
    if (verdict.toUpperCase().contains('FAKE')) {
      return Colors.red;
    } else if (verdict.toUpperCase().contains('REAL')) {
      return Colors.green;
    } else {
      return Colors.orange;
    }
  }
}
