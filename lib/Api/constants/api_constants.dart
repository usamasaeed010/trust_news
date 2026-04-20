
class ApiConstants {
  static const String baseUrl = 'https://fake-news-analyzer-gi7j.onrender.com';
  static const String analyzeEndpoint = '/analyze';

  // News Types
  static const String newsTypeText = 'text';
  static const String newsTypeImage = 'image';
  static const String newsTypeVideo = 'video';
  static const String newsTypeUrl = 'url';

  // Confidence Levels
  static const String confidenceHigh = 'HIGH';
  static const String confidenceMedium = 'MEDIUM';
  static const String confidenceLow = 'LOW';

  // Verdicts
  static const String verdictFake = 'FAKE';
  static const String verdictReal = 'REAL';
  static const String verdictLikelyReal = 'LIKELY REAL';
  static const String verdictLikelyFake = 'LIKELY FAKE';
  static const String verdictUncertain = 'UNCERTAIN';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);
  static const Duration sendTimeout = Duration(seconds: 60);
}