import 'dart:io';
import 'package:dio/dio.dart';

import '../api_model/analysis_response.dart';
import '../constants/api_constants.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio) {
    _dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
    );
  }

  /// 🔹 TEXT
  Future<AnalysisResponse> analyzeText({
    required String newsType,
    required String content,
  }) async {
    final formData = FormData.fromMap({
      'news_type': newsType,
      'content': content,
    });

    final response = await _dio.post(
      ApiConstants.analyzeEndpoint,
      data: formData,
    );

    return AnalysisResponse.fromJson(response.data);
  }

  /// 🔹 IMAGE
  Future<AnalysisResponse> analyzeImage({
    required String newsType,
    required File image,
  }) async {
    final formData = FormData.fromMap({
      'news_type': newsType,
      'image': await MultipartFile.fromFile(image.path),
    });

    final response = await _dio.post(
      ApiConstants.analyzeEndpoint,
      data: formData,
    );

    return AnalysisResponse.fromJson(response.data);
  }

  /// 🔹 VIDEO
  Future<AnalysisResponse> analyzeVideo({
    required String newsType,
    required File video,
  }) async {
    final formData = FormData.fromMap({
      'news_type': newsType,
      'video': await MultipartFile.fromFile(video.path),
    });

    final response = await _dio.post(
      ApiConstants.analyzeEndpoint,
      data: formData,
    );

    return AnalysisResponse.fromJson(response.data);
  }

  /// 🔹 URL
  Future<AnalysisResponse> analyzeUrl({
    required String newsType,
    required String url,
  }) async {
    final formData = FormData.fromMap({
      'news_type': newsType,
      'url': url,
    });

    final response = await _dio.post(
      ApiConstants.analyzeEndpoint,
      data: formData,
    );

    return AnalysisResponse.fromJson(response.data);
  }
}