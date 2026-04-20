import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/api_constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  DioClient._internal();

  Dio? _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<Dio> getDio() async {
    if (_dio != null) return _dio!; // ✅ reuse instance

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Accept': 'application/json',
          // ❌ REMOVE multipart here (important)
        },
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    _addInterceptors();
    return _dio!;
  }

  void _addInterceptors() {
    _dio!.interceptors.add(_AuthInterceptor(_secureStorage));

    if (kDebugMode) {
      _dio!.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          error: true,
        ),
      );
    }

    _dio!.interceptors.add(_ErrorInterceptor());
  }
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage secureStorage;

  _AuthInterceptor(this.secureStorage);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final token = await secureStorage.read(key: 'auth_token');

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      debugPrint("❌ Token read error: $e");
    }

    handler.next(options);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;

    switch (statusCode) {
      case 400:
        debugPrint("❌ Bad Request");
        break;
      case 401:
        debugPrint("❌ Unauthorized - Token expired");
        break;
      case 403:
        debugPrint("❌ Forbidden");
        break;
      case 404:
        debugPrint("❌ Not Found");
        break;
      case 500:
        debugPrint("❌ Server Error");
        break;
      default:
        debugPrint("❌ Unknown Error: ${err.message}");
    }

    handler.next(err);
  }
}