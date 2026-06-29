import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../providers/saved_providers.dart';

/// Screen listing all accommodations saved/bookmarked by the user.
/// Reacts automatically to updates and supports swipe-to-dismiss and pull-to-refresh.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedStaysAsync = ref.watch(savedAccommodationsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Saved Stays',
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh saved IDs which reactively reloads details list
            await ref.read(savedIdsProvider.notifier).loadSavedIds();
          },
          child: savedStaysAsync.when(
            data: (accommodations) {
              if (accommodations.isEmpty) {
                return EmptyState(
                  icon: Icons.bookmark_outline,
                  title: 'No Saved Stays',
                  description: 'Accommodations you bookmark will appear here. Find your favorite pilgrim stays, ashrams, and dharamshalas!',
                  actionText: 'Explore Stays',
                  onActionPressed: () => context.go('/home'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(
                  left: AppSpacing.marginMobile,
                  right: AppSpacing.marginMobile,
                  top: AppSpacing.marginMobile,
                  bottom: 100.0, // scroll clearance
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: accommodations.length,
                itemBuilder: (context, index) {
                  final item = accommodations[index];
                  
                  // Wrap in Dismissible for premium swipe-to-unsave interaction
                  return Dismissible(
                    key: Key('saved_${item.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                        size: 28,
                      ),
                    ),
                    onDismissed: (direction) async {
                      // Perform unsave action
                      await ref.read(savedIdsProvider.notifier).removeSave(item.id);
                      
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('"${item.title}" removed from saved stays'),
                            behavior: SnackBarBehavior.floating,
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () {
                                ref.read(savedIdsProvider.notifier).toggleSave(item.id);
                              },
                            ),
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AccommodationCard(
                        accommodation: item,
                        onTap: () => context.push('/place/${item.id}'),
                      ),
                    ),
                  );
                },
              );
            },
            error: (err, stack) => const Center(
              child: Text('Failed to load saved stays'),
            ),
            loading: () => ListView.builder(
              padding: const EdgeInsets.only(
                left: AppSpacing.marginMobile,
                right: AppSpacing.marginMobile,
                top: AppSpacing.marginMobile,
                bottom: 100.0,
              ),
              itemCount: 3,
              itemBuilder: (context, index) => const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: AccommodationCardSkeleton(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
