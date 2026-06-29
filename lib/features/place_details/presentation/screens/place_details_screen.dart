import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/facility_chip.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/rating_widget.dart';
import '../../../../core/widgets/review_card.dart';
import '../../../../core/widgets/sticky_bottom_cta.dart';
import '../../../../core/widgets/verified_badge.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../saved/presentation/providers/saved_providers.dart';
import '../providers/place_details_providers.dart';

/// Screen showing detailed information for a single accommodation stay.
/// Navigates strictly using the [id] parameter and fetches details reactively.
class PlaceDetailsScreen extends ConsumerWidget {
  final String id;

  const PlaceDetailsScreen({
    super.key,
    required this.id,
  });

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
  Widget build(BuildContext context, WidgetRef ref) {
    final placeAsync = ref.watch(placeDetailsProvider(id));
    final reviewsAsync = ref.watch(placeReviewsProvider(id));
    final isSavedAsync = ref.watch(isSavedProvider(id));

    return placeAsync.when(
      data: (place) {
        if (place == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Accommodation details not found.')),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              // Scrollable details body
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Dynamic Sliver App Bar with Image & Top Actions
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      backgroundColor: Colors.white,
                      leading: Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => context.pop(),
                          ),
                        ),
                      ),
                      actions: [
                        // Share Action Button
                        CircleAvatar(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          child: IconButton(
                            icon: const Icon(Icons.share, color: Colors.white, size: 20),
                            onPressed: () => _showNotification(context, 'Listing details copied!'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Save/Favorite Action Button
                        isSavedAsync.when(
                          data: (isSaved) => CircleAvatar(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            child: IconButton(
                              icon: Icon(
                                isSaved ? Icons.bookmark : Icons.bookmark_border,
                                color: isSaved ? AppColors.primaryContainer : Colors.white,
                                size: 20,
                              ),
                              onPressed: () async {
                                await ref.read(savedIdsProvider.notifier).toggleSave(place.id);
                                if (context.mounted) {
                                  _showNotification(
                                    context,
                                    isSaved ? 'Removed from saved stays' : 'Saved to favorites',
                                  );
                                }
                              },
                            ),
                          ),
                          error: (error, stack) => const SizedBox(),
                          loading: () => CircleAvatar(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            child: const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.marginMobile),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                             Hero(
                               tag: 'accommodation_image_${place.id}',
                               child: CachedNetworkImage(
                                 imageUrl: place.images.isNotEmpty
                                     ? place.images[0]
                                     : 'https://images.unsplash.com/photo-1590073844006-33379778ae09?auto=format&fit=crop&q=80&w=600',
                                 fit: BoxFit.cover,
                                 errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                               ),
                             ),
                            // Vignette gradient overlay
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.4),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.6),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.0, 0.4, 1.0],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Content Details
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.marginMobile),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Verification & Price Badges
                            Row(
                              children: [
                                if (place.verified) ...[
                                  const VerifiedBadge(),
                                  const SizedBox(width: 8),
                                ],
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: place.isFree ? AppColors.primary : AppColors.secondary,
                                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
                                  ),
                                  child: Text(
                                    place.isFree ? 'FREE STAY' : '₹${place.price.toStringAsFixed(0)} / Night',
                                    style: AppTypography.labelSm.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // 2. Title & Address
                            Text(
                              place.title,
                              style: AppTypography.headlineSm.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              place.address,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                            const Divider(height: 32),

                            // 3. About Section
                            _buildSectionHeader('About'),
                            Text(
                              place.description,
                              style: AppTypography.bodyLg.copyWith(
                                color: AppColors.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                            const Divider(height: 32),

                            // 4. Facilities Section
                            _buildSectionHeader('Facilities'),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: place.facilities.map((f) => FacilityChip(facility: f)).toList(),
                            ),
                            const Divider(height: 32),

                            // 5. Timings & Rules Section
                            _buildSectionHeader('Timings & Rules'),
                            Row(
                              children: [
                                const Icon(Icons.access_time, color: AppColors.primary, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Visitor Timings: ${place.timings}',
                                  style: AppTypography.bodyLg.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            if (place.rules.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ...place.rules.map((rule) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6.0, left: 28),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                                        Expanded(
                                          child: Text(
                                            rule,
                                            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                            ],
                            const Divider(height: 32),

                            // 6. Contact Information Section
                            _buildSectionHeader('Contact Info'),
                            if (place.contactName != null) ...[
                              Text(
                                'Manager: ${place.contactName}',
                                style: AppTypography.bodyLg.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            Row(
                              children: [
                                const Icon(Icons.phone, color: AppColors.secondary, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  place.contactPhone,
                                  style: AppTypography.bodyLg.copyWith(color: AppColors.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const Divider(height: 32),

                            // 7. Need Help Section (Report Button)
                            _buildSectionHeader('Need Help?'),
                            Text(
                              'Find any detail incorrect, outdated, or misleading? Please let us know so we can keep the community verified and correct.',
                              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SecondaryButton(
                                text: 'Report Incorrect Information',
                                onPressed: () => context.push('/place/${place.id}/report'),
                                icon: Icons.report_problem_outlined,
                                color: AppColors.error,
                              ),
                            ),
                            const Divider(height: 32),

                            // 8. Reviews Preview Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSectionHeader('Reviews'),
                                RatingWidget(
                                  rating: place.rating,
                                  reviewCount: place.reviewCount,
                                  iconSize: 20,
                                  textStyle: AppTypography.titleMd.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            reviewsAsync.when(
                              data: (reviews) {
                                if (reviews.isEmpty) {
                                  return Text(
                                    'No reviews yet. Be the first to share your experience!',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  );
                                }
                                return Column(
                                  children: [
                                    ...reviews.take(2).map((rev) => Padding(
                                          padding: const EdgeInsets.only(bottom: 12.0),
                                          child: ReviewCard(review: rev),
                                        )),
                                    if (reviews.length > 2) ...[
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: TextButton(
                                          child: const Text('Show All Reviews'),
                                          onPressed: () => context.push('/place/${place.id}/reviews'),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                              error: (e, s) => const Text('Failed to load reviews preview'),
                              loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            const SizedBox(height: AppSpacing.xxl),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 9. Sticky Bottom Bar
              StickyBottomCta(
                onCallPressed: () => _showNotification(context, 'Calling ${place.contactPhone}...'),
                onDirectionsPressed: () => _showNotification(context, 'Opening map directions for ${place.title}...'),
              ),
            ],
          ),
        );
      },
      error: (e, s) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Failed to load place details')),
      ),
      loading: () => Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LoadingSkeleton(height: 280, width: double.infinity),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.marginMobile),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LoadingSkeleton(height: 24, width: 120),
                    const SizedBox(height: 12),
                    const LoadingSkeleton(height: 32, width: 250),
                    const SizedBox(height: 8),
                    const LoadingSkeleton(height: 16, width: 180),
                    const SizedBox(height: 32),
                    const LoadingSkeleton(height: 20, width: 80),
                    const SizedBox(height: 12),
                    const LoadingSkeleton(height: 80, width: double.infinity),
                    const SizedBox(height: 32),
                    const LoadingSkeleton(height: 20, width: 100),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: List.generate(4, (_) => const LoadingSkeleton(height: 32, width: 80)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: AppTypography.titleLg.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}
