import 'package:get_storage/get_storage.dart';

import '../../Api/api_model/analysis_response.dart';

class AnalysisStorageService {
  static const String _historyKey = 'analysis_history';
  static const String _maxHistorySize = 'max_history_size';

  final GetStorage _storage;

  AnalysisStorageService() : _storage = GetStorage();

  // Save analysis result with complete data
  Future<void> saveAnalysis(AnalysisResponse result, String inputType, String inputValue) async {
    try {
      // Get existing history
      List<Map<String, dynamic>> history = getHistoryList();

      // Create complete history item with all data
      Map<String, dynamic> historyItem = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'inputType': inputType, // 'text', 'image', 'video', 'url'
        'inputValue': inputValue,
        'verdict': result.verdict,
        'confidence': result.confidence,
        'confidenceScore': result.confidenceScore,
        'fakePercentage': result.fakePercentage,
        'realPercentage': result.realPercentage,
        'summary': result.summary,
        'recommendation': result.recommendation,
        'newsType': result.newsType,
        'redFlags': result.redFlags,
        'trustworthySignals': result.trustworthySignals,
        'details': result.toJson(),
      };

      // Add to beginning of list (newest first)
      history.insert(0, historyItem);

      // Keep only last 50 items
      const maxItems = 50;
      if (history.length > maxItems) {
        history = history.sublist(0, maxItems);
      }

      // Save to storage
      await _storage.write(_historyKey, history);
      await _storage.write(_maxHistorySize, history.length);

      print('Analysis saved successfully. Total history: ${history.length}');
      print('Confidence Score: ${result.confidenceScore}');
      print('Fake Percentage: ${result.fakePercentage}%');
      print('Real Percentage: ${result.realPercentage}%');
    } catch (e) {
      print('Error saving analysis: $e');
      rethrow;
    }
  }

  // Get all history items
  List<Map<String, dynamic>> getHistoryList() {
    try {
      List<dynamic>? stored = _storage.read<List<dynamic>>(_historyKey);
      if (stored == null || stored.isEmpty) {
        return [];
      }

      // Convert to List<Map<String, dynamic>>
      return stored.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (e) {
      print('Error reading history: $e');
      return [];
    }
  }

  // Get limited history items
  List<Map<String, dynamic>> getHistory({int limit = 20}) {
    List<Map<String, dynamic>> history = getHistoryList();
    if (history.length > limit) {
      return history.sublist(0, limit);
    }
    return history;
  }

  // Get specific history item by ID
  Map<String, dynamic>? getHistoryById(String id) {
    try {
      List<Map<String, dynamic>> history = getHistoryList();
      return history.firstWhere((item) => item['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Delete specific history item
  Future<void> deleteHistoryItem(String id) async {
    try {
      List<Map<String, dynamic>> history = getHistoryList();
      history.removeWhere((item) => item['id'] == id);
      await _storage.write(_historyKey, history);
      await _storage.write(_maxHistorySize, history.length);
      print('History item deleted: $id');
    } catch (e) {
      print('Error deleting history item: $e');
      rethrow;
    }
  }

  // Clear all history
  Future<void> clearAllHistory() async {
    try {
      await _storage.remove(_historyKey);
      await _storage.write(_maxHistorySize, 0);
      print('All history cleared');
    } catch (e) {
      print('Error clearing history: $e');
      rethrow;
    }
  }

  // Get history count
  int getHistoryCount() {
    List<Map<String, dynamic>> history = getHistoryList();
    return history.length;
  }

  // Get history by verdict type (FAKE/REAL)
  List<Map<String, dynamic>> getHistoryByVerdict(String verdictType) {
    List<Map<String, dynamic>> history = getHistoryList();
    return history
        .where(
          (item) => item['verdict'].toString().toUpperCase().contains(verdictType.toUpperCase()),
        )
        .toList();
  }

  // Get history by date range
  List<Map<String, dynamic>> getHistoryByDateRange(DateTime startDate, DateTime endDate) {
    List<Map<String, dynamic>> history = getHistoryList();
    return history.where((item) {
      DateTime itemDate = DateTime.parse(item['timestamp']);
      return itemDate.isAfter(startDate) && itemDate.isBefore(endDate);
    }).toList();
  }

  // Search history by input value
  List<Map<String, dynamic>> searchHistory(String query) {
    List<Map<String, dynamic>> history = getHistoryList();
    return history.where((item) {
      String inputValue = item['inputValue'].toString().toLowerCase();
      return inputValue.contains(query.toLowerCase());
    }).toList();
  }
}
