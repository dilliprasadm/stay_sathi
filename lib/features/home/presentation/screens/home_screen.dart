import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/category_card.dart';
import '../../../../core/widgets/custom_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final accommodationsAsync = ref.watch(homeAccommodationsProvider);
    final selectedCategory = ref.watch(selectedCategoryIdProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(homeCategoriesProvider);
            ref.invalidate(homeAccommodationsProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find a Stay',
                            style: AppTypography.displayMd.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: AppColors.primary,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Explore India',
                                style: AppTypography.titleSm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Admin Mode Badge Button
                      InkWell(
                        onTap: () => context.push('/admin'),
                        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                            border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.admin_panel_settings, color: AppColors.secondary, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                'Admin',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Search Bar Trigger
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: GestureDetector(
                    onTap: () => context.push('/search'),
                    child: const AbsorbPointer(
                      child: CustomSearchBar(
                        hintText: 'Search city, dharamshala, ashram...',
                        readOnly: true,
                      ),
                    ),
                  ),
                ),
              ),

              // Categories Header
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Categories',
                    style: AppTypography.titleLg.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),

              // Categories List (Horizontal)
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 52,
                    child: categoriesAsync.when(
                      data: (categories) {
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              final isAllSelected = selectedCategory == null;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ChoiceChip(
                                  label: const Text('All Stays'),
                                  selected: isAllSelected,
                                  onSelected: (selected) {
                                    ref.read(selectedCategoryIdProvider.notifier).state = null;
                                  },
                                  showCheckmark: false,
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.surfaceContainerLow,
                                  labelStyle: AppTypography.labelLg.copyWith(
                                    color: isAllSelected ? Colors.white : AppColors.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }
                            final category = categories[index - 1];
                            final isSelected = selectedCategory == category.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: CategoryCard(
                                category: category,
                                isSelected: isSelected,
                                onTap: () {
                                  ref.read(selectedCategoryIdProvider.notifier).state =
                                      isSelected ? null : category.id;
                                },
                              ),
                            );
                          },
                        );
                      },
                      error: (err, stack) => const Center(child: Text('Failed to load categories')),
                      loading: () => ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                        scrollDirection: Axis.horizontal,
                        itemCount: 5,
                        itemBuilder: (context, index) => const Padding(
                          padding: EdgeInsets.only(right: 8.0),
                          child: LoadingSkeleton(height: 40, width: 100),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Listings Section Header
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.marginMobile,
                  AppSpacing.lg,
                  AppSpacing.marginMobile,
                  AppSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    selectedCategory == null ? 'Popular Accommodations' : 'Nearby Results',
                    style: AppTypography.titleLg.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),

              // Listings Grid/List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                sliver: accommodationsAsync.when(
                  data: (accommodations) {
                    if (accommodations.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: EmptyState(
                          icon: Icons.hotel_outlined,
                          title: 'No Stays Found',
                          description: 'We couldn\'t find any accommodations in this category right now.',
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = accommodations[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: AccommodationCard(
                              accommodation: item,
                              onTap: () => context.push('/place/${item.id}'),
                            ),
                          );
                        },
                        childCount: accommodations.length,
                      ),
                    );
                  },
                  error: (err, stack) => const SliverToBoxAdapter(
                    child: Center(child: Text('Failed to load accommodations')),
                  ),
                  loading: () => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.md),
                        child: AccommodationCardSkeleton(),
                      ),
                      childCount: 3,
                    ),
                  ),
                ),
              ),

              // Extra bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 110.0)),
            ],
          ),
        ),
      ),
    );
  }
}
