import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/accommodation_card.dart';
import '../../../../core/widgets/glass_container.dart';
import '../providers/explore_providers.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  // Map relative offsets for our mock stays in Rishikesh
  final Map<String, Alignment> _pinAlignments = {
    '2': const Alignment(-0.5, -0.2), // Parmarth Niketan Ashram
    '5': const Alignment(0.4, 0.1),   // Sadhana Ashram Retreat
  };

  void _showNotification(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapStaysAsync = ref.watch(mapAccommodationsProvider);
    final selectedStay = ref.watch(selectedMapAccommodationProvider);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Simulated Map Background (Stitch Designed Map Asset)
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDt7oURb_9N3gNnCC1quv7D8T8uKfJA5hChoaT2bJvQqiYCgNgPSVg70wUd8j-CeC-8E7axgquYnXXUCkKmaxPuR2gpQo-ezSpowNX1tlYTvHJ5MgTRABDYlmxg5TQryT_NMQPMwieOicHJfUr-G5PUdxUTecZOCB2AuOH0FVKpDkt5lmBSc9Buxx2sQQOJoQgIeZdQRhS53992zUU0knpjA_KIzYPvciJ0EmN28mmb588a7OrYuc-bM1G00iJW47_2jJpqV6Fnlic',
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: const Color(0xFFE5E3DF),
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: const Color(0xFFE5E3DF),
                child: const Icon(Icons.map, size: 50, color: AppColors.onSurfaceVariant),
              ),
            ),
          ),

          // 2. Interactive Map Pins Overlay
          Positioned.fill(
            child: mapStaysAsync.when(
              data: (stays) {
                // Keep only stays that have mock map offsets
                final mapStays = stays.where((s) => _pinAlignments.containsKey(s.id)).toList();

                return Stack(
                  children: mapStays.map((stay) {
                    final alignment = _pinAlignments[stay.id]!;
                    final isSelected = selectedStay?.id == stay.id;

                    return Align(
                      alignment: alignment,
                      child: GestureDetector(
                        onTap: () {
                          ref.read(selectedMapAccommodationProvider.notifier).state = stay;
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          transform: isSelected
                              ? (Matrix4.identity()..translate(0.0, -8.0, 0.0))
                              : Matrix4.identity(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : Colors.white,
                                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.15),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  stay.name.split(' ').first, // Show short first word
                                  style: AppTypography.labelSm.copyWith(
                                    color: isSelected ? Colors.white : AppColors.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Icon(
                                Icons.location_on,
                                color: isSelected ? AppColors.primary : Colors.red,
                                size: isSelected ? 40 : 32,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              error: (err, st) => const SizedBox(),
              loading: () => const SizedBox(),
            ),
          ),

          // 3. Top Floating Overlay Header
          Positioned(
            top: MediaQuery.of(context).padding.top + AppSpacing.sm,
            left: AppSpacing.marginMobile,
            right: AppSpacing.marginMobile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TopAppBar Bar Panel
                GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CURRENT LOCATION',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Text(
                              'Rishikesh, Uttarakhand',
                              style: AppTypography.titleMd.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.tune, color: AppColors.onSurfaceVariant),
                        onPressed: () => _showNotification(context, 'Advanced map filters coming soon!'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Map Quick Category Filters
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildMapFilterChip(
                        label: 'Ashrams',
                        icon: Icons.spa_outlined,
                        categoryId: 'ashrams',
                      ),
                      _buildMapFilterChip(
                        label: 'Dharamshalas',
                        icon: Icons.hotel_outlined,
                        categoryId: 'dharamshalas',
                      ),
                      _buildMapFilterChip(
                        label: 'Dormitories',
                        icon: Icons.single_bed_outlined,
                        categoryId: 'dormitories',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 4. Bottom Sliding Sheet / Stay Summary Card
          Positioned(
            left: AppSpacing.marginMobile,
            right: AppSpacing.marginMobile,
            bottom: AppSpacing.md + MediaQuery.of(context).padding.bottom,
            child: selectedStay != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Close button overlay
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close, size: 16, color: AppColors.onSurfaceVariant),
                          onPressed: () {
                            ref.read(selectedMapAccommodationProvider.notifier).state = null;
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Display Card
                      AccommodationCard(
                        accommodation: selectedStay,
                        onTap: () => context.push('/place/${selectedStay.id}'),
                      ),
                    ],
                  )
                : GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.touch_app_outlined, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Text(
                          'Tap a red pin on the map to explore stays',
                          style: AppTypography.titleSm.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapFilterChip({
    required String label,
    required IconData icon,
    required String categoryId,
  }) {
    final activeCategory = ref.watch(mapCategoryFilterProvider);
    final isSelected = activeCategory == categoryId;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        selected: isSelected,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surfaceContainerLowest.withValues(alpha: 0.9),
        labelStyle: AppTypography.labelLg.copyWith(
          color: isSelected ? Colors.white : AppColors.onSurface,
          fontWeight: FontWeight.bold,
        ),
        onSelected: (selected) {
          ref.read(mapCategoryFilterProvider.notifier).state = selected ? categoryId : null;
          ref.read(selectedMapAccommodationProvider.notifier).state = null; // Reset selection
        },
      ),
    );
  }
}
