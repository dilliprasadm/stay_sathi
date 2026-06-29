import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../models/search_criteria.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/search_providers.dart';

/// Screen displaying accommodation results matching a [SearchCriteria] query.
/// Allows real-time inline filter adjustments and pull-to-refresh reload actions.
class SearchResultsScreen extends ConsumerStatefulWidget {
  /// The initial criteria passed during page navigation.
  final SearchCriteria criteria;

  const SearchResultsScreen({
    super.key,
    required this.criteria,
  });

  @override
  ConsumerState<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch the active criteria for this results instance (enables in-place updates)
    final activeCriteria = ref.watch(activeSearchCriteriaProvider(widget.criteria));
    final activeCriteriaNotifier = ref.read(activeSearchCriteriaProvider(widget.criteria).notifier);

    final resultsAsync = ref.watch(searchResultsProvider(activeCriteria));
    final categoriesAsync = ref.watch(homeCategoriesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Stays Found',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Inline filter chips bar
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: AppColors.surfaceContainer, width: 1)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                child: Row(
                  children: [
                    // Tune filter icon button
                    InkWell(
                      onTap: () {
                        // Sync current filters to input state provider and launch Filters
                        ref.read(searchCriteriaProvider.notifier).apply(activeCriteria);
                        context.pushNamed(AppRoutes.filters).then((_) {
                          // Read back the updated filter selections when returning
                          final updatedFilters = ref.read(searchCriteriaProvider);
                          activeCriteriaNotifier.state = updatedFilters;
                        });
                      },
                      borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                          border: Border.all(color: AppColors.surfaceContainer),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tune, size: 16, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text(
                              'Filters',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Verified Only Chip
                    FilterChip(
                      label: const Text('Verified Only'),
                      selected: activeCriteria.verifiedOnly,
                      showCheckmark: true,
                      selectedColor: AppColors.primaryContainer,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: activeCriteria.verifiedOnly ? AppColors.primary : AppColors.onSurfaceVariant,
                      ),
                      onSelected: (selected) {
                        activeCriteriaNotifier.state = activeCriteria.copyWith(verifiedOnly: selected);
                      },
                    ),
                    const SizedBox(width: 6),

                    // Free Stays Chip
                    FilterChip(
                      label: const Text('Free Stays'),
                      selected: activeCriteria.freeOnly,
                      showCheckmark: true,
                      selectedColor: AppColors.primaryContainer,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: activeCriteria.freeOnly ? AppColors.primary : AppColors.onSurfaceVariant,
                      ),
                      onSelected: (selected) {
                        activeCriteriaNotifier.state = activeCriteria.copyWith(freeOnly: selected);
                      },
                    ),
                    const SizedBox(width: 6),

                    // Price Limit Chip
                    if (activeCriteria.maxPrice != null)
                      InputChip(
                        label: Text('Under ₹${activeCriteria.maxPrice!.toInt()}'),
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                        backgroundColor: AppColors.primaryContainer,
                        onDeleted: () {
                          activeCriteriaNotifier.state = activeCriteria.copyWith(maxPrice: null);
                        },
                      ),

                    // Category Name Chip
                    if (activeCriteria.categoryId != null)
                      categoriesAsync.when(
                        data: (categories) {
                          final cat = categories.firstWhere(
                            (c) => c.id == activeCriteria.categoryId,
                            orElse: () => categoryPlaceholder(activeCriteria.categoryId!),
                          );
                          return InputChip(
                            label: Text(cat.title),
                            labelStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            backgroundColor: AppColors.primaryContainer,
                            onDeleted: () {
                              activeCriteriaNotifier.state = activeCriteria.copyWith(categoryId: null);
                            },
                          );
                        },
                        error: (error, stack) => const SizedBox(),
                        loading: () => const SizedBox(),
                      ),

                    // Query search term chip
                    if (activeCriteria.query.isNotEmpty)
                      InputChip(
                        label: Text('"${activeCriteria.query}"'),
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                        onDeleted: () {
                          activeCriteriaNotifier.state = activeCriteria.copyWith(query: '');
                        },
                      ),
                  ],
                ),
              ),
            ),

            // 2. Result Count Header
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.marginMobile, AppSpacing.md, AppSpacing.marginMobile, AppSpacing.sm),
              child: resultsAsync.when(
                data: (accommodations) {
                  final count = accommodations.length;
                  final locationTerm = activeCriteria.query.isNotEmpty
                      ? activeCriteria.query
                      : (activeCriteria.city ?? '');
                  final countText = locationTerm.isNotEmpty
                      ? '$count stay${count == 1 ? "" : "s"} found in "$locationTerm"'
                      : '$count stay${count == 1 ? "" : "s"} found';

                  return Text(
                    countText,
                    style: AppTypography.titleSm.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceVariant,
                    ),
                  );
                },
                error: (error, stack) => const SizedBox(),
                loading: () => const LoadingSkeleton(height: 20, width: 180),
              ),
            ),

            // 3. Results List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(searchResultsProvider(activeCriteria));
                },
                child: resultsAsync.when(
                  data: (accommodations) {
                    if (accommodations.isEmpty) {
                      return EmptyState(
                        icon: Icons.search_off_outlined,
                        title: 'No Stays Found',
                        description: 'We couldn\'t find any listings matching your search constraints. Try adjusting or clearing your filters.',
                        actionText: 'Clear Filters',
                        onActionPressed: () {
                          activeCriteriaNotifier.state = const SearchCriteria();
                        },
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile, vertical: AppSpacing.sm),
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
                    child: Text('Failed to load search results'),
                  ),
                  loading: () => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile, vertical: AppSpacing.sm),
                    itemCount: 3,
                    itemBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: AccommodationCardSkeleton(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Placeholder category generator if list preloading is in progress
  dynamic categoryPlaceholder(String id) {
    return dynamic;
  }
}

// Fallback helper class for categories
class CategoryPlaceholder {
  final String id;
  final String title;
  const CategoryPlaceholder(this.id, this.title);
}

// Helper function to return simple mock category
CategoryPlaceholder categoryPlaceholder(String id) {
  return CategoryPlaceholder(id, id[0].toUpperCase() + id.substring(1));
}
