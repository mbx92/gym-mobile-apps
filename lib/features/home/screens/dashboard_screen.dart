import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/providers/auth_provider.dart';
import 'admin_dashboard_content.dart';
import 'member_dashboard_content.dart';

/// Dashboard Screen - Shows different content based on user role
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    // Check if user is member (not staff/admin)
    final isMember = user?.isMember ?? false;

    if (isMember) {
      return const MemberDashboardContent();
    } else {
      return const AdminDashboardContent();
    }
  }
}
