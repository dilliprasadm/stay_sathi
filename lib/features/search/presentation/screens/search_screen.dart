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

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchFiltersProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    final filters = ref.read(searchFiltersProvider);
    final queryParams = <String, String>{};
    if (_searchController.text.isNotEmpty) {
      queryParams['q'] = _searchController.text;
    }
    if (filters.categoryId != null) {
      queryParams['category'] = filters.categoryId!;
    }
    if (filters.maxPrice != null) {
      queryParams['maxPrice'] = filters.maxPrice!.toStringAsFixed(0);
    }
    if (filters.onlyVerified) {
      queryParams['verified'] = 'true';
    }

    context.push(
      Uri(path: '/search-results', queryParameters: queryParams).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final filters = ref.watch(searchFiltersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search & Filters',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input Field
              Text(
                'Where are you going?',
                style: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                autofocus: true,
                style: AppTypography.bodyLg,
                decoration: InputDecoration(
                  hintText: 'City name, state, or specific stay...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.onSurfaceVariant),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _searchController.clear(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Categories selection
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
                        ref.read(searchFiltersProvider.notifier).setCategory(
                              selected ? cat.id : null,
                            );
                      },
                    );
                  }).toList(),
                ),
                error: (err, stack) => const Text('Failed to load categories'),
                loading: () => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Verification status switch
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                  border: Border.all(color: AppColors.surfaceContainer),
                ),
                child: SwitchListTile(
                  title: Text(
                    'Verified Listings Only',
                    style: AppTypography.titleSm.copyWith(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Show accommodations reviewed and verified by StaySathi admins',
                    style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  value: filters.onlyVerified,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) {
                    ref.read(searchFiltersProvider.notifier).toggleVerified();
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Pricing filters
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
                  ref.read(searchFiltersProvider.notifier).setMaxPrice(
                        val == 1000.0 ? null : val,
                      );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Search Trigger
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Search Accommodations',
                  onPressed: _triggerSearch,
                  icon: Icons.search,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
