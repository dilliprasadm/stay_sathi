import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/repositories/report_repository.dart';
import '../providers/admin_providers.dart';

class AdminReportDetailsScreen extends ConsumerWidget {
  final String id;

  const AdminReportDetailsScreen({
    super.key,
    required this.id,
  });

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return AppColors.warning;
      case 'RESOLVED':
        return AppColors.success;
      case 'DISMISSED':
        return AppColors.onSurfaceVariant.withValues(alpha: 0.6);
      default:
        return AppColors.onSurfaceVariant;
    }
  }

  void _handleStatusChange(BuildContext context, WidgetRef ref, String newStatus, String name) async {
    final repo = ref.read(reportRepositoryProvider);

    try {
      await repo.updateReportStatus(id, newStatus);

      // Update statistics and queue
      ref.invalidate(adminReportsProvider);
      ref.invalidate(adminStatsProvider);

      // Log activity
      ref.read(adminRecentActivityProvider.notifier).addActivity(
            'Report status changed',
            'Report #$id for "$name" was marked as $newStatus.',
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report successfully marked as $newStatus'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update report status')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminReportsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Report Details',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: reportsAsync.when(
        data: (reports) {
          final index = reports.indexWhere((r) => r.id == id);
          if (index == -1) {
            return const Center(child: Text('Report not found'));
          }
          final report = reports[index];

          final dateStr = '${report.createdAt.day}/${report.createdAt.month}/${report.createdAt.year}';
          final statusColor = _getStatusColor(report.status);

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.marginMobile),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Summary Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                    border: Border.all(color: AppColors.surfaceContainer),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
                              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              report.status.toUpperCase(),
                              style: AppTypography.labelSm.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            dateStr,
                            style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        report.reason,
                        style: AppTypography.headlineSm.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stay: ${report.accommodationName}',
                        style: AppTypography.bodyLg.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Description Detail
                Text(
                  'User Description Details',
                  style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        report.description,
                        style: AppTypography.bodyLg.copyWith(
                          color: AppColors.onSurface,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Resolve / Dismiss Action buttons (visible if Pending)
                if (report.status.toUpperCase() == 'PENDING') ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          child: const Text('Dismiss Report'),
                          onPressed: () => _handleStatusChange(
                            context,
                            ref,
                            'dismissed',
                            report.accommodationName,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: PrimaryButton(
                          text: 'Resolve Report',
                          icon: Icons.check,
                          onPressed: () => _handleStatusChange(
                            context,
                            ref,
                            'resolved',
                            report.accommodationName,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          );
        },
        error: (e, s) => const Center(child: Text('Failed to load report details')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
