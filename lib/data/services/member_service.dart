import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/api_constants.dart';

/// Member Service - API calls for member portal
class MemberService {
  late final Dio _dio;

  MemberService() {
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
  }

  /// Set authorization token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Get member dashboard
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await _dio.get(ApiConstants.memberDashboard);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all available services
  Future<Map<String, dynamic>> getServices({String? type}) async {
    try {
      final response = await _dio.get(
        ApiConstants.memberServices,
        queryParameters: type != null ? {'type': type} : null,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get membership plans only
  Future<Map<String, dynamic>> getMembershipPlans() async {
    try {
      final response = await _dio.get(ApiConstants.memberServicesMembership);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get class packages only
  Future<Map<String, dynamic>> getClassPackages() async {
    try {
      final response = await _dio.get(ApiConstants.memberServicesClasses);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get PT packages only
  Future<Map<String, dynamic>> getPTPackages() async {
    try {
      final response = await _dio.get(ApiConstants.memberServicesPT);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get member's active services
  Future<Map<String, dynamic>> getMyServices() async {
    try {
      final response = await _dio.get(ApiConstants.memberMyServices);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Subscribe to a service
  /// Requires servicePlanId, paymentMethod, and customerId (member ID)
  Future<Map<String, dynamic>> subscribeService({
    required String servicePlanId,
    required String paymentMethod,
    required String customerId,
  }) async {
    try {
      final payload = {
        'servicePlanId': servicePlanId,
        'paymentMethod': paymentMethod,
        'customerId': customerId,
      };

      // Debug: Print payload
      debugPrint('Subscribe payload: $payload');

      final response = await _dio.post(
        ApiConstants.memberServicesSubscribe,
        data: payload,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get transaction history
  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int limit = 10,
    String? status,
    String? type,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.memberTransactions,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
          if (type != null) 'type': type,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get transaction detail
  Future<Map<String, dynamic>> getTransactionDetail(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.memberTransactions}/$id');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get restaurant menu
  Future<Map<String, dynamic>> getRestaurantMenu({
    String? search,
    String? category,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.memberRestaurantMenu,
        queryParameters: {
          if (search != null) 'search': search,
          if (category != null) 'category': category,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Place restaurant order
  Future<Map<String, dynamic>> placeRestaurantOrder({
    required List<Map<String, dynamic>> items,
    String? notes,
    required String paymentMethod,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.memberRestaurantOrder,
        data: {'items': items, 'notes': notes, 'paymentMethod': paymentMethod},
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get restaurant order history
  Future<Map<String, dynamic>> getRestaurantOrders({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.memberRestaurantOrders,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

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
          return 'Session expired. Please login again.';
        } else if (statusCode == 403) {
          return 'This feature is not available in your subscription plan.';
        } else if (statusCode == 404) {
          return 'Data not found.';
        } else if (statusCode >= 500) {
          return 'Server error. Please try again later.';
        }
        return message;
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
