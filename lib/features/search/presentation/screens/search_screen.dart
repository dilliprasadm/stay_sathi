import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/category_card.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../models/search_criteria.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/search_providers.dart';

/// Screen responsible for entering search terms, pre-selecting quick city/category filters,
/// and viewing/clearing recent search queries history.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchCriteriaProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onTextChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {}); // Redraw suffix icons when text changes
  }

  void _submitSearch(String query) {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    // Save to history
    ref.read(recentSearchesProvider.notifier).addQuery(cleanQuery);

    final filters = ref.read(searchCriteriaProvider);
    final criteria = SearchCriteria(
      query: cleanQuery,
      categoryId: filters.categoryId,
      maxPrice: filters.maxPrice,
      verifiedOnly: filters.verifiedOnly,
    );

    // Route to Search Results with query parameters
    context.push(Uri(path: '/search-results', queryParameters: criteria.toQueryParameters()).toString());
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final recentSearchesAsync = ref.watch(recentSearchesProvider);

    final popularCities = const [
      'Tirupati',
      'Varanasi',
      'Rishikesh',
      'Haridwar',
      'Amritsar',
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Search Stays',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Search input + filter button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.marginMobile,
                vertical: AppSpacing.sm,
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                autofocus: true,
                style: AppTypography.bodyLg,
                textInputAction: TextInputAction.search,
                onSubmitted: _submitSearch,
                decoration: InputDecoration(
                  hintText: 'City, state, or specific stay...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.onSurfaceVariant),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchController.clear();
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.tune, color: AppColors.primary),
                        onPressed: () {
                          // Unfocus keyboard and navigate to filter screen
                          _focusNode.unfocus();
                          ref.read(searchCriteriaProvider.notifier).setQuery(_searchController.text);
                          context.pushNamed(AppRoutes.filters);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.md),

                    // 2. Recent Searches
                    recentSearchesAsync.when(
                      data: (history) {
                        if (history.isEmpty) return const SizedBox();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Searches',
                                    style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      ref.read(recentSearchesProvider.notifier).clearHistory();
                                    },
                                    child: const Text('Clear All'),
                                  ),
                                ],
                              ),
                            ),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: history.take(4).length,
                              itemBuilder: (context, index) {
                                final query = history[index];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                                  leading: const Icon(Icons.history, color: AppColors.onSurfaceVariant),
                                  title: Text(query, style: AppTypography.bodyMd),
                                  trailing: const Icon(Icons.north_west, size: 16, color: AppColors.onSurfaceVariant),
                                  onTap: () {
                                    _submitSearch(query);
                                  },
                                );
                              },
                            ),
                            const Divider(height: 32),
                          ],
                        );
                      },
                      error: (error, stack) => const SizedBox(),
                      loading: () => const SizedBox(),
                    ),

                    // 3. Popular Cities
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                      child: Text(
                        'Popular Cities',
                        style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                      child: Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: popularCities.map((city) {
                          return ActionChip(
                            avatar: const Icon(Icons.location_on, size: 16, color: AppColors.primary),
                            label: Text(city),
                            labelStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w500),
                            backgroundColor: AppColors.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
                              side: const BorderSide(color: Colors.transparent),
                            ),
                            onPressed: () {
                              _submitSearch(city);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(height: 48),

                    // 4. Categories Shortcuts
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                      child: Text(
                        'Browse by Stay Type',
                        style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 52,
                      child: categoriesAsync.when(
                        data: (categories) => ListView.builder(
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
                                  final criteria = SearchCriteria(categoryId: category.id);
                                  context.push(Uri(path: '/search-results', queryParameters: criteria.toQueryParameters()).toString());
                                },
                              ),
                            );
                          },
                        ),
                        error: (error, stack) => const Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                          child: Text('Failed to load categories'),
                        ),
                        loading: () => ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                          scrollDirection: Axis.horizontal,
                          itemCount: 4,
                          itemBuilder: (context, index) => const Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: LoadingSkeleton(height: 40, width: 100),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
