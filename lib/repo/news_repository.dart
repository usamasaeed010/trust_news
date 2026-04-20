import 'dart:io';
import 'package:dio/dio.dart';

import '../Api/api_model/analysis_response.dart';
import '../Api/dio/DioClient.dart';
import '../Api/constants/api_constants.dart';

class NewsRepository {
  late Dio _dio;

  NewsRepository() {
    _init();
  }

  Future<void> _init() async {
    _dio = await DioClient().getDio();
  }

  /// 🔹 TEXT
  Future<AnalysisResponse> analyzeText(String content) async {
    try {
      final formData = FormData.fromMap({
        'news_type': ApiConstants.newsTypeText,
        'content': content,
      });

      final response = await _dio.post(
        ApiConstants.analyzeEndpoint,
        data: formData,
      );

      return AnalysisResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to analyze text: $e');
    }
  }

  /// 🔹 IMAGE
  Future<AnalysisResponse> analyzeImage(String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'news_type': ApiConstants.newsTypeImage,
        'image': await MultipartFile.fromFile(imagePath),
      });

      final response = await _dio.post(
        ApiConstants.analyzeEndpoint,
        data: formData,
      );

      return AnalysisResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to analyze image: $e');
    }
  }

  /// 🔹 VIDEO
  Future<AnalysisResponse> analyzeVideo(String videoPath) async {
    try {
      final formData = FormData.fromMap({
        'news_type': ApiConstants.newsTypeVideo,
        'video': await MultipartFile.fromFile(videoPath),
      });

      final response = await _dio.post(
        ApiConstants.analyzeEndpoint,
        data: formData,
      );

      return AnalysisResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to analyze video: $e');
    }
  }

  /// 🔹 URL
  Future<AnalysisResponse> analyzeUrl(String url) async {
    try {
      final formData = FormData.fromMap({
        'news_type': ApiConstants.newsTypeUrl,
        'url': url,
      });

      final response = await _dio.post(
        ApiConstants.analyzeEndpoint,
        data: formData,
      );

      return AnalysisResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to analyze URL: $e');
    }
  }

  // 🔥 Error Handling (same as yours, improved slightly)
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Check internet.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout.';
      case DioExceptionType.badResponse:
        return _handleStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      default:
        return 'Network error.';
    }
  }

  String _handleStatusCode(int? statusCode, dynamic data) {
    switch (statusCode) {
      case 400:
        return 'Bad request.';
      case 401:
        return 'Unauthorized.';
      case 403:
        return 'Forbidden.';
      case 404:
        return 'Endpoint not found.';
      case 413:
        return 'File too large.';
      case 500:
        return 'Server error.';
      default:
        if (data != null && data is Map && data['message'] != null) {
          return data['message'];
        }
        return 'Something went wrong.';
    }
  }
}