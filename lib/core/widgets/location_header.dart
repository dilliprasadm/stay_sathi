import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/app_dimensions.dart';
import '../services/location/providers/location_provider.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

/// A reusable, standalone header widget that manages location permission prompts
/// and displays the user's geocoded city and state.
///
/// Can be embedded in Home, Explore, Search, or Map screens.
class LocationHeader extends ConsumerWidget {
  /// Callback triggered when the user clicks the "Search by City" option on error.
  final VoidCallback? onSearchByCity;

  const LocationHeader({
    super.key,
    this.onSearchByCity,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationProvider);
    final notifier = ref.read(locationProvider.notifier);

    // 1. Loading State
    if (locationState.isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(color: AppColors.surfaceContainer),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Locating...',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    // 2. Error State
    if (locationState.errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(color: AppColors.surfaceContainer),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.location_off_outlined, color: AppColors.error, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Location permission denied.',
                    style: AppTypography.titleSm.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Enable location to discover nearby accommodations.',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Enable Location',
                    onPressed: () => notifier.refreshLocation(),
                    color: AppColors.primary,
                  ),
                ),
                if (onSearchByCity != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Search by City',
                      onPressed: onSearchByCity,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }

    // 3. Success State
    if (locationState.location != null) {
      final loc = locationState.location!;
      return InkWell(
        onTap: () => notifier.refreshLocation(),
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                color: AppColors.primary,
                size: AppDimensions.iconSm + 2,
              ),
              const SizedBox(width: 4),
              Text(
                '${loc.city}, ${loc.state}',
                style: AppTypography.titleSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 4. Default / Idle State (📍 Use Current Location)
    return InkWell(
      onTap: () => notifier.refreshLocation(),
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.my_location,
              color: AppColors.primary,
              size: AppDimensions.iconSm + 2,
            ),
            const SizedBox(width: 4),
            Text(
              'Use Current Location',
              style: AppTypography.titleSm.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
