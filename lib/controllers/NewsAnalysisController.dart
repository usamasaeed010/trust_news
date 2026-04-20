import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../Api/api_model/analysis_response.dart';
import '../local/analysis_storage_service.dart';
import '../repo/news_repository.dart';

class NewsAnalysisController extends GetxController {
  final NewsRepository _repository = NewsRepository();
  final AnalysisStorageService _storageService = AnalysisStorageService(); // Add storage service

  // States
  var isLoading = false.obs;
  var analysisResult = Rxn<AnalysisResponse>();
  var errorMessage = ''.obs;
  var selectedImagePath = ''.obs;
  var selectedVideoPath = ''.obs;
  var selectedFileName = ''.obs;

  // Add history list
  var historyList = <Map<String, dynamic>>[].obs;

  // Controllers
  final TextEditingController textController = TextEditingController();
  final TextEditingController urlController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadHistory(); // Load history when controller initializes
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
    if (textController.text.trim().isEmpty) {
      _showError('Please enter some text to analyze');
      return;
    }

    await _performAnalysis(
          () async => await _repository.analyzeText(textController.text.trim()),
      'text',
      textController.text.trim(),
    );
  }

  // Pick and Analyze Image
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      selectedImagePath.value = image.path;
      selectedFileName.value = image.name;
      await _performAnalysis(
            () async => await _repository.analyzeImage(image.path),
        'image',
        image.name,
      );
    }
  }

  // Pick and Analyze Video
  Future<void> pickVideo() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );

    if (result != null) {
      selectedVideoPath.value = result.files.single.path!;
      selectedFileName.value = result.files.single.name;
      await _performAnalysis(
            () async => await _repository.analyzeVideo(result.files.single.path!),
        'video',
        result.files.single.name,
      );
    }
  }

  // Analyze URL
  Future<void> analyzeUrl() async {
    if (urlController.text.trim().isEmpty) {
      _showError('Please enter a URL to analyze');
      return;
    }

    if (!_isValidUrl(urlController.text.trim())) {
      _showError('Please enter a valid URL');
      return;
    }

    await _performAnalysis(
          () async => await _repository.analyzeUrl(urlController.text.trim()),
      'url',
      urlController.text.trim(),
    );
  }

  // Generic analysis method with storage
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

        // Save to storage
        await _storageService.saveAnalysis(result, inputType, inputValue);

        // Refresh history list
        loadHistory();

        _showSuccess(result);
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

  // Delete history item
  Future<void> deleteHistoryItem(String id) async {
    try {
      await _storageService.deleteHistoryItem(id);
      loadHistory(); // Refresh the list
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
      backgroundColor: result.verdictColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: Icon(result.verdictIcon, color: Colors.white),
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

  // Get confidence icon based on confidence level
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

  // Get confidence text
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

  // Get confidence color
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

  // Get verdict gradient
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

  // Get verdict icon
  IconData getVerdictIcon(String verdict) {
    if (verdict.toUpperCase().contains('FAKE')) {
      return Icons.warning_amber_rounded;
    } else if (verdict.toUpperCase().contains('REAL')) {
      return Icons.verified_rounded;
    } else {
      return Icons.help_outline_rounded;
    }
  }

  // Get verdict color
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