import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';

/// API Service using Dio HTTP client
/// Based on FLUTTER-INTEGRATION-GUIDE.md
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptor for logging (debug)
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, error: true),
    );
  }

  /// Set authorization token for authenticated requests
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clear authorization token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// Login request - matches backend /auth/login endpoint
  /// Response: { token, user, tenant, subscription }
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.authLogin,
        data: {'email': email, 'password': password},
      );

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Register new tenant - matches backend /auth/register endpoint
  Future<Map<String, dynamic>> register({
    required String tenantName,
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String planId = 'basic',
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.authRegister,
        data: {
          'tenantName': tenantName,
          'email': email,
          'password': password,
          'fullName': fullName,
          'phone': phone,
          'planId': planId,
        },
      );

      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Refresh token
  Future<Map<String, dynamic>> refreshToken() async {
    try {
      final response = await _dio.post(ApiConstants.authRefresh);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.authProfile);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic GET request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic POST request
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return {'success': true, 'data': response.data};
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors
  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        final message = e.response?.data?['message'] ?? 'Unknown error';

        if (statusCode == 401) {
          return 'Invalid email or password';
        } else if (statusCode == 403) {
          return 'Access denied';
        } else if (statusCode == 404) {
          return 'User not found';
        } else if (statusCode >= 500) {
          return 'Server error. Please try again later.';
        }
        return message;
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
