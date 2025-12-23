/// User Model - Based on actual backend API response
class User {
  final String id; // UUID string
  final String email;
  final String? fullName;
  final String? phone;
  final String role; // "admin", "user", etc - simple string
  final bool isSuperAdmin;
  final Map<String, dynamic>? tenant; // Nested tenant object

  User({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    required this.role,
    required this.isSuperAdmin,
    this.tenant,
  });

  /// Create User from JSON (matches actual backend response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString(),
      phone: json['phone']?.toString(),
      role: json['role']?.toString() ?? 'user',
      isSuperAdmin: json['isSuperAdmin'] == true,
      tenant: json['tenant'] is Map
          ? Map<String, dynamic>.from(json['tenant'])
          : null,
    );
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'role': role,
      'isSuperAdmin': isSuperAdmin,
      'tenant': tenant,
    };
  }

  /// Display name - prefer fullName, fallback to email
  String get displayName => (fullName?.isNotEmpty == true) ? fullName! : email;

  /// Get tenant name
  String get tenantName => tenant?['name']?.toString() ?? 'Unknown';

  /// Get tenant ID
  String get tenantId => tenant?['id']?.toString() ?? '';

  // Role helpers
  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isStaff => role.toLowerCase() == 'staff' || isAdmin;
  bool get isMember => role.toLowerCase() == 'member';

  /// Check if user has access to admin/staff features
  bool get hasStaffAccess => isAdmin || isStaff || isSuperAdmin;
}
