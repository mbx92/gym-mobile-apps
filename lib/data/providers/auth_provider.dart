import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

/// Authentication State
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Auth Provider - Manages authentication state
class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final FlutterSecureStorage _secureStorage;

  AuthState _state = AuthState.initial;
  User? _user;
  Map<String, dynamic>? _tenant;
  Map<String, dynamic>? _subscription;
  String? _errorMessage;

  AuthProvider({ApiService? apiService, FlutterSecureStorage? secureStorage})
    : _apiService = apiService ?? ApiService(),
      _secureStorage = secureStorage ?? const FlutterSecureStorage();

  // Getters
  AuthState get state => _state;
  User? get user => _user;
  Map<String, dynamic>? get tenant => _tenant;
  Map<String, dynamic>? get subscription => _subscription;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;

  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _tenantKey = 'tenant_data';
  static const String _subscriptionKey = 'subscription_data';

  /// Initialize - Check if user is already logged in
  Future<void> initialize() async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: _tokenKey);

      if (token != null) {
        _apiService.setAuthToken(token);

        // Load cached data
        final prefs = await SharedPreferences.getInstance();
        final userData = prefs.getString(_userKey);
        final tenantData = prefs.getString(_tenantKey);
        final subscriptionData = prefs.getString(_subscriptionKey);

        if (userData != null) {
          _user = User.fromJson(jsonDecode(userData));
        }
        if (tenantData != null) {
          _tenant = Map<String, dynamic>.from(jsonDecode(tenantData));
        }
        if (subscriptionData != null) {
          _subscription = Map<String, dynamic>.from(
            jsonDecode(subscriptionData),
          );
        }

        _state = AuthState.authenticated;
      } else {
        _state = AuthState.unauthenticated;
      }
    } catch (e) {
      debugPrint('Initialize error: $e');
      _state = AuthState.unauthenticated;
    }

    notifyListeners();
  }

  /// Login with email and password
  Future<bool> login({required String email, required String password}) async {
    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.login(
        email: email,
        password: password,
      );

      // Debug: Print response structure
      debugPrint('Login response: $response');

      // Extract data from response - handle various response structures
      final token = response['token']?.toString();

      // User data might be in 'user' or 'data' or directly in response
      Map<String, dynamic>? userData;
      if (response['user'] is Map) {
        userData = Map<String, dynamic>.from(response['user']);
      } else if (response['data'] is Map && response['data']['user'] is Map) {
        userData = Map<String, dynamic>.from(response['data']['user']);
      }

      if (token != null && token.isNotEmpty && userData != null) {
        // Save token securely
        await _secureStorage.write(key: _tokenKey, value: token);
        _apiService.setAuthToken(token);

        // Save user data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userKey, jsonEncode(userData));

        // Handle tenant data
        if (response['tenant'] is Map) {
          _tenant = Map<String, dynamic>.from(response['tenant']);
          await prefs.setString(_tenantKey, jsonEncode(_tenant));
        }

        // Handle subscription data
        if (response['subscription'] is Map) {
          _subscription = Map<String, dynamic>.from(response['subscription']);
          await prefs.setString(_subscriptionKey, jsonEncode(_subscription));
        }

        // Parse user
        _user = User.fromJson(userData);
        _state = AuthState.authenticated;
        notifyListeners();
        return true;
      } else {
        throw 'Invalid response: token or user data missing';
      }
    } catch (e) {
      debugPrint('Login error: $e');
      _errorMessage = e.toString();
      _state = AuthState.error;
      notifyListeners();
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      await _secureStorage.delete(key: _tokenKey);

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      await prefs.remove(_tenantKey);
      await prefs.remove(_subscriptionKey);

      _apiService.clearAuthToken();

      _user = null;
      _tenant = null;
      _subscription = null;
      _state = AuthState.unauthenticated;
    } catch (e) {
      _state = AuthState.unauthenticated;
    }

    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    if (_state == AuthState.error) {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }
}
