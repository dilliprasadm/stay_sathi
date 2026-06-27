import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../providers/search_providers.dart';

class SearchResultsScreen extends ConsumerWidget {
  final String? query;
  final String? category;
  final String? maxPrice;
  final String? verified;

  const SearchResultsScreen({
    super.key,
    this.query,
    this.category,
    this.maxPrice,
    this.verified,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Parse values
    final double? parsedMaxPrice = maxPrice != null ? double.tryParse(maxPrice!) : null;
    final bool parsedVerified = verified == 'true';

    final filters = SearchFilters(
      query: query ?? '',
      categoryId: category,
      maxPrice: parsedMaxPrice,
      onlyVerified: parsedVerified,
    );

    final resultsAsync = ref.watch(searchResultsProvider(filters));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search Results',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter summary tags bar
          if (query != null || category != null || maxPrice != null || verified != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.marginMobile,
                vertical: AppSpacing.sm,
              ),
              color: AppColors.surfaceContainerLow,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'Filters: ',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (query != null && query!.isNotEmpty)
                      _buildFilterChip('"$query"'),
                    if (category != null)
                      _buildFilterChip(category!.toUpperCase()),
                    if (parsedMaxPrice != null)
                      _buildFilterChip(parsedMaxPrice == 0.0 ? 'Free' : 'Under ₹${parsedMaxPrice.toStringAsFixed(0)}'),
                    if (parsedVerified)
                      _buildFilterChip('Verified Only'),
                  ],
                ),
              ),
            ),

          // Listings
          Expanded(
            child: resultsAsync.when(
              data: (accommodations) {
                if (accommodations.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No Stays Found',
                    description: 'We couldn\'t find any listings matching your search constraints. Try adjusting or clearing your filters.',
                    actionText: 'Adjust Filters',
                    onActionPressed: () => context.pop(),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.marginMobile),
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
                padding: const EdgeInsets.all(AppSpacing.marginMobile),
                itemCount: 3,
                itemBuilder: (context, index) => const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: AccommodationCardSkeleton(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: Text(
        text,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
