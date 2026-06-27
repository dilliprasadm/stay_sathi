import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../providers/saved_providers.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We fetch the saved stays
    final savedStaysAsync = ref.watch(savedAccommodationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Saved Stays',
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(savedAccommodationsProvider),
          ),
        ],
      ),
      body: savedStaysAsync.when(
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
              bottom: 100.0,
            ),
            itemCount: accommodations.length,
            itemBuilder: (context, index) {
              final item = accommodations[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AccommodationCard(
                  accommodation: item,
                  onTap: () => context.push('/place/${item.id}'),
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
    );
  }
}
