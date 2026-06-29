import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../providers/admin_providers.dart';

class AdminAccommodationsScreen extends ConsumerWidget {
  const AdminAccommodationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(adminAccommodationsProvider);
    final repository = ref.watch(accommodationRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Accommodations',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/admin/accommodations/add'),
          ),
        ],
      ),
      body: listAsync.when(
        data: (accommodations) {
          if (accommodations.isEmpty) {
            return Center(
              child: Text(
                'No accommodations found. Create a new listing!',
                style: AppTypography.bodyLg.copyWith(color: AppColors.onSurfaceVariant),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.marginMobile),
            itemCount: accommodations.length,
            itemBuilder: (context, index) {
              final item = accommodations[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    item.title,
                    style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${item.city}, ${item.state} • ${item.categoryId.toUpperCase()}',
                    style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    child: Icon(Icons.business, color: AppColors.primary),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.secondary, size: 20),
                        onPressed: () => context.push('/admin/accommodations/edit/${item.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () {
                          // Show delete confirmation dialog
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Listing?'),
                              content: Text('Are you sure you want to delete "${item.title}"? This action cannot be undone.'),
                              actions: [
                                TextButton(
                                  child: const Text('Cancel'),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                TextButton(
                                  child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                                  onPressed: () async {
                                    await repository.deleteAccommodation(item.id);
                                    ref.invalidate(adminAccommodationsProvider);
                                    ref.invalidate(adminStatsProvider);
                                    
                                    // Add log activity
                                    ref.read(adminRecentActivityProvider.notifier)
                                        .addActivity('Accommodation deleted', '"${item.title}" has been removed.');
                                    
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Accommodation deleted successfully')),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        error: (e, s) => const Center(child: Text('Failed to load accommodations')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
