import 'package:go_router/go_router.dart';
import '../../data/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/home/screens/main_shell.dart';
import '../../features/home/screens/dashboard_screen.dart';
import '../../features/members/screens/members_screen.dart';
import '../../features/pos/screens/pos_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/membership/screens/my_membership_screen.dart';
import '../../features/services/screens/browse_services_screen.dart';

/// App Router Configuration
class AppRouter {
  final AuthProvider authProvider;

  AppRouter(this.authProvider);

  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: authProvider,
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authProvider.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      // If not logged in and not on login page, redirect to login
      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      // If logged in and on login page, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return '/';
      }

      return null;
    },
    routes: [
      // Login route
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // Dashboard - for all users
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),

          // Members - for staff/admin only
          GoRoute(
            path: '/members',
            name: 'members',
            builder: (context, state) => const MembersScreen(),
          ),

          // POS - for staff/admin only
          GoRoute(
            path: '/pos',
            name: 'pos',
            builder: (context, state) => const POSScreen(),
          ),

          // My Membership - for members only
          GoRoute(
            path: '/my-membership',
            name: 'my-membership',
            builder: (context, state) => const MyMembershipScreen(),
          ),

          // Browse Services - for members only
          GoRoute(
            path: '/services',
            name: 'services',
            builder: (context, state) => const BrowseServicesScreen(),
          ),

          // Profile - for all users
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}
