import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// API Constants for Gym Mobile App
/// Automatically detects platform and uses correct base URL
class ApiConstants {
  /// Get the correct base URL based on platform
  static String get baseUrl {
    const port = '8000';
    const apiPath = '/api/v1';

    if (kIsWeb) {
      // Web (Chrome, Edge, etc.)
      return 'http://localhost:$port$apiPath';
    }

    if (Platform.isAndroid) {
      // Android emulator - 10.0.2.2 maps to host's localhost
      return 'http://10.0.2.2:$port$apiPath';
    }

    if (Platform.isIOS) {
      // iOS simulator - localhost works directly
      return 'http://localhost:$port$apiPath';
    }

    // Windows, macOS, Linux desktop
    return 'http://localhost:$port$apiPath';
  }

  // Auth endpoints
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authRefresh = '/auth/refresh';
  static const String authLogout = '/auth/logout';
  static const String authProfile = '/auth/profile';

  // User endpoints
  static const String users = '/users';

  // Tenant endpoints
  static const String tenants = '/tenants';

  // Gym endpoints
  static const String members = '/gym/members';
  static const String memberships = '/gym/memberships';

  // POS endpoints
  static const String products = '/pos/products';
  static const String pos = '/pos';

  // Transaction endpoints
  static const String transactions = '/transactions';

  // Dashboard & Reports
  static const String dashboard = '/dashboard';
  static const String reports = '/reports';

  // Restaurant endpoints
  static const String restaurant = '/restaurant';

  // Member Portal endpoints (for role: member)
  static const String memberDashboard = '/member/dashboard';
  static const String memberServices = '/member/services';
  static const String memberServicesMembership = '/member/services/membership';
  static const String memberServicesClasses = '/member/services/classes';
  static const String memberServicesPT = '/member/services/pt';
  static const String memberServicesSubscribe = '/member/services/subscribe';
  static const String memberMyServices = '/member/services/my-services';
  static const String memberTransactions = '/member/transactions';
  static const String memberRestaurantMenu = '/member/restaurant/menu';
  static const String memberRestaurantOrder = '/member/restaurant/order';
  static const String memberRestaurantOrders = '/member/restaurant/orders';

  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
