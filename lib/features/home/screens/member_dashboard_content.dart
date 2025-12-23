import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/member_provider.dart';
import '../../qrcode/screens/qr_code_screen.dart';

/// Member Dashboard Content - Dashboard for member role
class MemberDashboardContent extends StatefulWidget {
  const MemberDashboardContent({super.key});

  @override
  State<MemberDashboardContent> createState() => _MemberDashboardContentState();
}

class _MemberDashboardContentState extends State<MemberDashboardContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MemberProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final member = context.watch<MemberProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              member.memberInfo?['fullName'] ?? user?.displayName ?? 'Member',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => member.loadDashboard(),
          ),
        ],
      ),
      body: member.isLoading
          ? const Center(child: CircularProgressIndicator())
          : member.errorMessage != null
          ? _buildError(context, member)
          : _buildContent(context, user, member),
    );
  }

  Widget _buildError(BuildContext context, MemberProvider member) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              member.errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => member.loadDashboard(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, user, MemberProvider member) {
    final memberInfo = member.memberInfo;
    final activeServices = member.activeServices ?? [];
    final stats = member.stats;
    final hasRestaurant = member.hasRestaurant;

    return RefreshIndicator(
      onRefresh: () => member.loadDashboard(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Member Card
            _buildMemberCard(context, user, memberInfo),

            const SizedBox(height: 24),

            // My Services Section
            Text(
              'My Services',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),

            if (activeServices.isEmpty)
              _buildNoActiveServices(context)
            else
              ...activeServices
                  .take(3)
                  .map((service) => _buildServiceCard(context, service)),

            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.qr_code,
                  label: 'My QR Code',
                  subtitle: 'For check-in',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QrCodeScreen()),
                    );
                  },
                ),
                _buildActionCard(
                  context,
                  icon: Icons.shopping_bag,
                  label: 'Buy Package',
                  subtitle: 'Membership & Classes',
                  onTap: () => context.push('/services'),
                ),
                _buildActionCard(
                  context,
                  icon: Icons.history,
                  label: 'Transactions',
                  subtitle: 'View history',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Transaction history coming soon!'),
                      ),
                    );
                  },
                ),
                // Restaurant action - only show if feature is enabled
                if (hasRestaurant)
                  _buildActionCard(
                    context,
                    icon: Icons.restaurant_menu,
                    label: 'Restaurant',
                    subtitle: 'Order food',
                    color: AppTheme.accentColor,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Restaurant ordering coming soon!'),
                        ),
                      );
                    },
                  )
                else
                  _buildActionCard(
                    context,
                    icon: Icons.calendar_today,
                    label: 'Schedule',
                    subtitle: 'Class schedule',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Schedule feature coming soon!'),
                        ),
                      );
                    },
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Stats Summary
            if (stats != null && (stats['totalSpent'] ?? 0) > 0)
              _buildTotalSpent(context, stats['totalSpent']),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCard(
    BuildContext context,
    user,
    Map<String, dynamic>? memberInfo,
  ) {
    final name = memberInfo?['fullName'] ?? user?.displayName ?? 'Member';
    final status = memberInfo?['membershipStatus'] ?? 'active';
    final joinDate = memberInfo?['joinDate'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: status == 'active'
              ? [AppTheme.primaryColor, AppTheme.secondaryColor]
              : [Colors.grey.shade700, Colors.grey.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (status == 'active' ? AppTheme.primaryColor : Colors.grey)
                .withAlpha(80),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    user?.tenantName ?? 'Gym',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusBgColor(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _getStatusTextColor(status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.badge_outlined,
                size: 16,
                color: Colors.white.withAlpha(180),
              ),
              const SizedBox(width: 6),
              Text(
                'ID: ${user?.id.substring(0, 8).toUpperCase() ?? '---'}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withAlpha(200),
                ),
              ),
              if (joinDate != null) ...[
                const SizedBox(width: 16),
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.white.withAlpha(180),
                ),
                const SizedBox(width: 6),
                Text(
                  'Since ${_formatDate(joinDate)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withAlpha(200),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoActiveServices(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getCardBorderColor(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.card_membership_outlined,
            size: 48,
            color: AppTheme.getTextMuted(context),
          ),
          const SizedBox(height: 16),
          Text(
            'No active services',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Purchase a membership or class package to get started!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.getTextMuted(context)),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => context.push('/services'),
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Browse Packages'),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Map<String, dynamic> service) {
    // Try servicePlan first (new API), then serviceType (old API)
    final servicePlan =
        service['servicePlan'] as Map<String, dynamic>? ??
        service['serviceType'] as Map<String, dynamic>?;
    final name = servicePlan?['name'] ?? 'Service';
    final type =
        servicePlan?['serviceType'] ?? servicePlan?['type'] ?? 'membership';
    final endDate = service['endDate'];
    final remainingSessions = service['remainingSessions'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getCardBorderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getTypeColor(type).withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getTypeIcon(type), color: _getTypeColor(type)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                if (remainingSessions != null)
                  Text(
                    '$remainingSessions sessions left',
                    style: TextStyle(
                      color: AppTheme.getTextSecondary(context),
                      fontSize: 13,
                    ),
                  )
                else if (endDate != null)
                  Text(
                    'Valid until ${_formatDate(endDate)}',
                    style: TextStyle(
                      color: AppTheme.getTextSecondary(context),
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppTheme.getTextMuted(context)),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    final cardColor = color ?? AppTheme.primaryColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.getSurfaceColor(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.getCardBorderColor(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cardColor.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: cardColor, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSpent(BuildContext context, num totalSpent) {
    final formatted = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(totalSpent);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              color: AppTheme.successColor,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Spent',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(formatted, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusBgColor(String status) {
    // Use white/transparent for all statuses for subtle look
    return Colors.white.withAlpha(30);
  }

  Color _getStatusTextColor(String status) {
    // Use white with opacity for subtle look
    return Colors.white.withAlpha(220);
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'membership':
        return AppTheme.primaryColor;
      case 'class':
        return AppTheme.secondaryColor;
      case 'personal_training':
        return AppTheme.accentColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'membership':
        return Icons.card_membership;
      case 'class':
        return Icons.group;
      case 'personal_training':
        return Icons.sports;
      default:
        return Icons.fitness_center;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
