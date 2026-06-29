import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/location/providers/location_provider.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/category_card.dart';
import '../../../../core/widgets/custom_search_bar.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/location_header.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../providers/home_providers.dart';

/// The primary Home landing screen of the StaySathi application.
/// Coordinates locations, categories, and accommodation listings using Riverpod.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final featuredAsync = ref.watch(homeFeaturedAccommodationsProvider);
    final recentlyAddedAsync = ref.watch(homeRecentlyAddedAccommodationsProvider);
    final popularNearYouAsync = ref.watch(homePopularNearYouProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh location, featured list, popular list, and recently added list
            await ref.read(locationProvider.notifier).refreshLocation();
            ref.invalidate(homeFeaturedAccommodationsProvider);
            ref.invalidate(homeRecentlyAddedAccommodationsProvider);
            ref.invalidate(homePopularNearYouProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Header (Location & Admin Mode Button)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Reusable Location Header
                          LocationHeader(
                            onSearchByCity: () => context.pushNamed(AppRoutes.search),
                          ),
                          // Admin mode toggle button
                          InkWell(
                            onTap: () => context.pushNamed(AppRoutes.adminDashboard),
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
                      const SizedBox(height: 12),
                      Text(
                        'Find a Stay',
                        style: AppTypography.displayMd.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Search Bar Section (Fake Input leading to Search Screen)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: GestureDetector(
                    onTap: () => context.pushNamed(AppRoutes.search),
                    child: const AbsorbPointer(
                      child: CustomSearchBar(
                        hintText: 'Search city, dharamshala, ashram...',
                        readOnly: true,
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Category List Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                        child: Text(
                          'Categories',
                          style: AppTypography.titleMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 52,
                        child: categoriesAsync.when(
                          data: (categories) {
                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: CategoryCard(
                                    category: category,
                                    isSelected: false,
                                    onTap: () {
                                      // Navigate to search results with preselected category
                                      context.push('/search-results?category=${category.id}');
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
                    ],
                  ),
                ),
              ),

              // 4. Featured Accommodations Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                        child: Text(
                          'Featured Stays',
                          style: AppTypography.titleMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 300,
                        child: featuredAsync.when(
                          data: (accommodations) {
                            if (accommodations.isEmpty) {
                              return const Center(child: Text('No featured accommodations yet'));
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                              scrollDirection: Axis.horizontal,
                              itemCount: accommodations.length,
                              itemBuilder: (context, index) {
                                final item = accommodations[index];
                                return Container(
                                  width: 280,
                                  margin: const EdgeInsets.only(right: AppSpacing.md),
                                  child: AccommodationCard(
                                    accommodation: item,
                                    onTap: () => context.push('/place/${item.id}'),
                                  ),
                                );
                              },
                            );
                          },
                          error: (err, stack) => const Center(child: Text('Failed to load featured stays')),
                          loading: () => ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            itemBuilder: (context, index) => Container(
                              width: 280,
                              margin: const EdgeInsets.only(right: AppSpacing.md),
                              child: const AccommodationCardSkeleton(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Popular Near You Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.marginMobile,
                  vertical: AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Popular Near You',
                        style: AppTypography.titleMd.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      popularNearYouAsync.when(
                        data: (accommodations) {
                          if (accommodations == null) {
                            // Location service is off/rejection empty state
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                                border: Border.all(color: AppColors.surfaceContainer),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.location_off_outlined,
                                    size: 48,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'Discover Stays Near You',
                                    style: AppTypography.titleMd.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onSurface,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Please enable location services or search by city manually to find accommodations nearby.',
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.8),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SecondaryButton(
                                          text: 'Enable Location',
                                          onPressed: () => ref.read(locationProvider.notifier).refreshLocation(),
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: PrimaryButton(
                                          text: 'Search by City',
                                          onPressed: () => context.pushNamed(AppRoutes.search),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }

                          if (accommodations.isEmpty) {
                            return const Center(child: Text('No accommodations found near you'));
                          }

                          // Render nearby accommodations vertically
                          return Column(
                            children: accommodations.take(3).map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                child: AccommodationCard(
                                  accommodation: item,
                                  onTap: () => context.push('/place/${item.id}'),
                                ),
                              );
                            }).toList(),
                          );
                        },
                        error: (err, stack) => const Center(child: Text('Failed to load nearby stays')),
                        loading: () => Column(
                          children: List.generate(
                            2,
                            (index) => const Padding(
                              padding: EdgeInsets.only(bottom: AppSpacing.md),
                              child: AccommodationCardSkeleton(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 6. Recently Added Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                        child: Text(
                          'Recently Added',
                          style: AppTypography.titleMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 300,
                        child: recentlyAddedAsync.when(
                          data: (accommodations) {
                            if (accommodations.isEmpty) {
                              return const Center(child: Text('No recently added accommodations yet'));
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                              scrollDirection: Axis.horizontal,
                              itemCount: accommodations.length,
                              itemBuilder: (context, index) {
                                final item = accommodations[index];
                                return Container(
                                  width: 280,
                                  margin: const EdgeInsets.only(right: AppSpacing.md),
                                  child: AccommodationCard(
                                    accommodation: item,
                                    onTap: () => context.push('/place/${item.id}'),
                                  ),
                                );
                              },
                            );
                          },
                          error: (err, stack) => const Center(child: Text('Failed to load recently added stays')),
                          loading: () => ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                            scrollDirection: Axis.horizontal,
                            itemCount: 3,
                            itemBuilder: (context, index) => Container(
                              width: 280,
                              margin: const EdgeInsets.only(right: AppSpacing.md),
                              child: const AccommodationCardSkeleton(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 7. Extra bottom padding (ensures bar overlay doesn't block listings)
              const SliverToBoxAdapter(child: SizedBox(height: 110.0)),
            ],
          ),
        ),
      ),
    );
  }
}
