import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/statistic_card.dart';
import '../providers/admin_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  void _showNotification(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);
    final activities = ref.watch(adminRecentActivityProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Dashboard',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(adminStatsProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminStatsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.marginMobile),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Grid
                Text(
                  'Overview',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                statsAsync.when(
                  data: (stats) => GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.7,
                    children: [
                      StatisticCard(
                        title: 'Total Stays',
                        value: stats.totalAccommodations.toString(),
                        icon: Icons.hotel_outlined,
                        iconColor: AppColors.primary,
                      ),
                      StatisticCard(
                        title: 'Verified',
                        value: stats.verifiedListings.toString(),
                        icon: Icons.verified_outlined,
                        iconColor: AppColors.primary,
                      ),
                      StatisticCard(
                        title: 'Open Reports',
                        value: stats.openReports.toString(),
                        icon: Icons.report_problem_outlined,
                        iconColor: AppColors.error,
                      ),
                      StatisticCard(
                        title: 'Categories',
                        value: stats.totalCategories.toString(),
                        icon: Icons.category_outlined,
                        iconColor: AppColors.secondary,
                      ),
                    ],
                  ),
                  error: (e, s) => const Center(child: Text('Failed to load stats')),
                  loading: () => GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.7,
                    children: List.generate(
                      4,
                      (index) => const LoadingSkeleton(height: 80, borderRadius: AppRadius.lg),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Quick Actions Section
                Text(
                  'Quick Actions',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                    border: Border.all(color: AppColors.surfaceContainer),
                  ),
                  child: GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: [
                      _buildActionButton(
                        context,
                        icon: Icons.add_business_outlined,
                        label: 'Add Stay',
                        color: AppColors.primary,
                        onTap: () => context.push('/admin/accommodations/add'),
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.edit_note_outlined,
                        label: 'Manage Stays',
                        color: AppColors.secondary,
                        onTap: () => context.push('/admin/accommodations'),
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.feedback_outlined,
                        label: 'User Reports',
                        color: AppColors.error,
                        onTap: () => context.push('/admin/reports'),
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.grid_view_outlined,
                        label: 'Categories',
                        color: Colors.blueGrey,
                        onTap: () => _showNotification(context, 'Category Management is locked in Version 1.0.0'),
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.bar_chart_outlined,
                        label: 'Analytics',
                        color: Colors.purple,
                        onTap: () => _showNotification(context, 'Analytics metrics will be loaded in Version 2.0.0'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Recent Activities
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Activity',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear_all, size: 20),
                      onPressed: () => _showNotification(context, 'Activity log is auto-managed'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activities.length,
                  itemBuilder: (context, index) {
                    final act = activities[index];
                    final timeAgo = '${DateTime.now().difference(act.timestamp).inHours}h ago';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.surfaceContainer,
                          child: Icon(Icons.notifications_outlined, color: AppColors.onSurfaceVariant),
                        ),
                        title: Text(
                          act.title,
                          style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          act.description,
                          style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                        trailing: Text(
                          timeAgo,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
