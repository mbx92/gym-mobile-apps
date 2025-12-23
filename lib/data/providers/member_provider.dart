import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/member_service.dart';

/// Member Provider - State management for member portal features
class MemberProvider extends ChangeNotifier {
  final MemberService _memberService;
  final FlutterSecureStorage _secureStorage;

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _dashboard;
  Map<String, dynamic>? _myServices;
  List<dynamic>? _transactions;
  List<dynamic>? _availableServices;

  MemberProvider({
    MemberService? memberService,
    FlutterSecureStorage? secureStorage,
  }) : _memberService = memberService ?? MemberService(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get dashboard => _dashboard;
  Map<String, dynamic>? get myServices => _myServices;
  List<dynamic>? get transactions => _transactions;
  List<dynamic>? get availableServices => _availableServices;

  // Dashboard data getters
  Map<String, dynamic>? get memberInfo => _dashboard?['member'];
  List<dynamic>? get activeServices => _dashboard?['activeServices'];
  List<dynamic>? get recentTransactions => _dashboard?['recentTransactions'];
  Map<String, dynamic>? get stats => _dashboard?['stats'];
  Map<String, dynamic>? get features => _dashboard?['features'];
  bool get hasRestaurant => features?['restaurant'] == true;

  /// Member ID / Customer ID (from member dashboard data)
  String? get memberId => memberInfo?['id']?.toString();

  /// Initialize with token
  Future<void> initialize(String token) async {
    _memberService.setAuthToken(token);
  }

  /// Load member dashboard
  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token != null) {
        _memberService.setAuthToken(token);
      }

      final response = await _memberService.getDashboard();
      _dashboard = response['data'];

      // Debug: Print member info
      debugPrint('Member Dashboard loaded:');
      debugPrint('  Member ID: ${memberInfo?['id']}');
      debugPrint('  Member Name: ${memberInfo?['fullName']}');
      debugPrint('  Active Services: ${activeServices?.length ?? 0}');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load my active services
  Future<void> loadMyServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token != null) {
        _memberService.setAuthToken(token);
      }

      final response = await _memberService.getMyServices();
      _myServices = response['data'];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load available services
  Future<void> loadAvailableServices({String? type}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token != null) {
        _memberService.setAuthToken(token);
      }

      Map<String, dynamic> response;

      // Use specific endpoints for each type
      switch (type) {
        case 'membership':
          response = await _memberService.getMembershipPlans();
          _availableServices = response['data'];
          break;
        case 'class':
          response = await _memberService.getClassPackages();
          _availableServices = response['data'];
          break;
        case 'personal_training':
          response = await _memberService.getPTPackages();
          _availableServices = response['data'];
          break;
        default:
          // All services
          response = await _memberService.getServices();
          // Response could be { data: { all: [...], grouped: {...} } } or { data: [...] }
          final data = response['data'];
          if (data is Map && data['all'] != null) {
            _availableServices = data['all'];
          } else if (data is List) {
            _availableServices = data;
          } else {
            _availableServices = [];
          }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load transaction history
  Future<void> loadTransactions({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token != null) {
        _memberService.setAuthToken(token);
      }

      final response = await _memberService.getTransactions(
        page: page,
        limit: limit,
      );
      _transactions = response['data']?['transactions'];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to a service
  /// Requires servicePlanId, paymentMethod, and userId (from auth)
  Future<Map<String, dynamic>?> subscribeToService({
    required String servicePlanId,
    required String paymentMethod,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _secureStorage.read(key: 'auth_token');
      if (token != null) {
        _memberService.setAuthToken(token);
      }

      debugPrint('=== SUBSCRIBE DEBUG ===');
      debugPrint('User ID (customerId): $userId');
      debugPrint('Service Plan ID: $servicePlanId');
      debugPrint('Payment Method: $paymentMethod');

      final response = await _memberService.subscribeService(
        servicePlanId: servicePlanId,
        paymentMethod: paymentMethod,
        customerId: userId,
      );
      _isLoading = false;
      notifyListeners();

      // Reload dashboard after subscription
      await loadDashboard();

      return response['data'];
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _dashboard = null;
    _myServices = null;
    _transactions = null;
    _availableServices = null;
    _errorMessage = null;
    notifyListeners();
  }
}
