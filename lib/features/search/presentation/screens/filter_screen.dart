import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/search_providers.dart';

/// Screen allowing users to select and apply search filters.
class FilterScreen extends ConsumerWidget {
  const FilterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final filters = ref.watch(searchCriteriaProvider);
    final filtersNotifier = ref.read(searchCriteriaProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Filters',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () => filtersNotifier.reset(),
            child: Text(
              'Reset All',
              style: AppTypography.labelLg.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.marginMobile),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Stay Type Section
                    Text(
                      'Stay Type',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    categoriesAsync.when(
                      data: (categories) => Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: categories.map((cat) {
                          final isSelected = filters.categoryId == cat.id;
                          return ChoiceChip(
                            label: Text(cat.title),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surfaceContainerLow,
                            labelStyle: AppTypography.bodyMd.copyWith(
                              color: isSelected ? Colors.white : AppColors.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                            onSelected: (selected) {
                              filtersNotifier.setCategory(selected ? cat.id : null);
                            },
                          );
                        }).toList(),
                      ),
                      error: (err, stack) => const Text('Failed to load categories'),
                      loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    const Divider(height: 48),

                    // 2. Verified listings switch
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                        border: Border.all(color: AppColors.surfaceContainer),
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Verified Listings Only',
                          style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Show accommodations reviewed and verified by StaySathi admins',
                          style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                        value: filters.verifiedOnly,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) {
                          filtersNotifier.toggleVerified();
                        },
                      ),
                    ),
                    const Divider(height: 48),

                    // 3. Price filter
                    Text(
                      'Price Range (Per Night)',
                      style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Free Stays',
                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          filters.maxPrice == null
                              ? 'Any Price'
                              : filters.maxPrice == 0.0
                                  ? 'Free Only'
                                  : 'Up to ₹${filters.maxPrice!.toStringAsFixed(0)}',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: filters.maxPrice ?? 1000.0,
                      min: 0.0,
                      max: 1000.0,
                      divisions: 10,
                      activeColor: AppColors.primary,
                      inactiveColor: AppColors.surfaceContainer,
                      label: filters.maxPrice == 0.0
                          ? 'Free'
                          : '₹${filters.maxPrice?.toStringAsFixed(0)}',
                      onChanged: (val) {
                        filtersNotifier.setMaxPrice(val == 1000.0 ? null : val);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            // Apply button bottom bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.marginMobile),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Apply Filters',
                  onPressed: () => context.pop(),
                  icon: Icons.check,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
