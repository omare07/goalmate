// API Client
// Handles HTTP requests with authentication and error handling

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/models/api_response.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _baseUrl = 'http://localhost:3000/api/v1';
  static const String _tokenKey = 'auth_token';

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_authInterceptor());
    _dio.interceptors.add(_errorInterceptor());
    _dio.interceptors.add(_loggingInterceptor());
  }

  // Auth token interceptor
  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        // Handle token expiration
        if (error.response?.statusCode == 401) {
          // Try to refresh token
          try {
            await refreshToken();
            // Retry original request
            final options = error.requestOptions;
            final token = await getToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            final response = await _dio.fetch(options);
            return handler.resolve(response);
          } catch (e) {
            // Refresh failed, clear token and redirect to login
            await clearToken();
            return handler.next(error);
          }
        }
        return handler.next(error);
      },
    );
  }

  // Error handling interceptor
  Interceptor _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        if (error.response != null) {
          // API error response
          final data = error.response!.data;
          if (data is Map<String, dynamic> && data['error'] != null) {
            final apiError = ApiError.fromJson(data['error']);
            throw ApiException(
              message: apiError.message,
              code: apiError.code,
              statusCode: error.response!.statusCode,
            );
          }
        } else {
          // Network error
          throw ApiException(
            message: 'Network error: ${error.message}',
            code: 'NETWORK_ERROR',
          );
        }
        return handler.next(error);
      },
    );
  }

  // Logging interceptor (development only)
  Interceptor _loggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        print('[API Request] ${options.method} ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('[API Response] ${response.statusCode} ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        print('[API Error] ${error.message}');
        return handler.next(error);
      },
    );
  }

  // Token management
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // Token refresh
  Future<void> refreshToken() async {
    final response = await _dio.post('/auth/refresh');
    final data = response.data['data'];
    if (data != null && data['token'] != null) {
      await saveToken(data['token']);
    }
  }

  // HTTP methods
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      final apiResponse = ApiResponse.fromJson(
        response.data,
        (json) => fromJson(json as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data as T;
      }
      throw ApiException(
        message: apiResponse.error?.message ?? 'Unknown error',
        code: apiResponse.error?.code ?? 'UNKNOWN_ERROR',
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException(
        message: e.message ?? 'Request failed',
        code: 'REQUEST_FAILED',
      );
    }
  }

  Future<T> post<T>(
    String path, {
    Map<String, dynamic>? data,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.post(path, data: data);
      final apiResponse = ApiResponse.fromJson(
        response.data,
        (json) => fromJson(json as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data as T;
      }
      throw ApiException(
        message: apiResponse.error?.message ?? 'Unknown error',
        code: apiResponse.error?.code ?? 'UNKNOWN_ERROR',
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException(
        message: e.message ?? 'Request failed',
        code: 'REQUEST_FAILED',
      );
    }
  }

  Future<T> patch<T>(
    String path, {
    Map<String, dynamic>? data,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await _dio.patch(path, data: data);
      final apiResponse = ApiResponse.fromJson(
        response.data,
        (json) => fromJson(json as Map<String, dynamic>),
      );
      if (apiResponse.success && apiResponse.data != null) {
        return apiResponse.data as T;
      }
      throw ApiException(
        message: apiResponse.error?.message ?? 'Unknown error',
        code: apiResponse.error?.code ?? 'UNKNOWN_ERROR',
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException(
        message: e.message ?? 'Request failed',
        code: 'REQUEST_FAILED',
      );
    }
  }

  Future<void> delete(String path) async {
    try {
      await _dio.delete(path);
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException(
        message: e.message ?? 'Request failed',
        code: 'REQUEST_FAILED',
      );
    }
  }
}

// API Exception class
class ApiException implements Exception {
  final String message;
  final String code;
  final int? statusCode;

  ApiException({
    required this.message,
    required this.code,
    this.statusCode,
  });

  @override
  String toString() => 'ApiException: $message (code: $code)';
}
