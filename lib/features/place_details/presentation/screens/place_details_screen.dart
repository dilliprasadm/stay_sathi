import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/facility_chip.dart';
import '../../../../core/widgets/outlined_button.dart';
import '../../../../core/widgets/rating_widget.dart';
import '../../../../core/widgets/review_card.dart';
import '../../../../core/widgets/sticky_bottom_cta.dart';
import '../../../../core/widgets/verified_badge.dart';
import '../../../../data/repositories/accommodation_repository.dart';
import '../providers/place_details_providers.dart';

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
    final repository = ref.watch(accommodationRepositoryProvider);

    return placeAsync.when(
      data: (place) {
        if (place == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Accommodation details not found.')),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              // Scrollable Details
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Dynamic Sliver App Bar
                    SliverAppBar(
                      expandedHeight: 280,
                      pinned: true,
                      leading: CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.4),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.pop(),
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: place.imageUrls.isNotEmpty
                                  ? place.imageUrls[0]
                                  : 'https://images.unsplash.com/photo-1590073844006-33379778ae09?auto=format&fit=crop&q=80&w=600',
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                            ),
                            // Gradient overlay
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.5),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.7),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Title & Quick Info
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.marginMobile),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (place.isVerified) ...[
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
                            Text(
                              place.name,
                              style: AppTypography.headlineSm.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              place.address,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 16),

                            // Top Quick Actions
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildQuickAction(
                                  icon: Icons.phone_outlined,
                                  label: 'Call',
                                  onTap: () => _showNotification(context, 'Calling ${place.contactPhone}...'),
                                ),
                                _buildQuickAction(
                                  icon: Icons.directions_outlined,
                                  label: 'Directions',
                                  onTap: () => _showNotification(context, 'Opening Maps to ${place.city}...'),
                                ),
                                isSavedAsync.when(
                                  data: (isSaved) => _buildQuickAction(
                                    icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                                    label: 'Save',
                                    iconColor: isSaved ? AppColors.primary : AppColors.onSurfaceVariant,
                                    onTap: () async {
                                      await repository.toggleSaveAccommodation(place.id);
                                      ref.invalidate(isSavedProvider(place.id));
                                      _showNotification(context, isSaved ? 'Removed from saved stays' : 'Saved to favorites');
                                    },
                                  ),
                                  error: (e, s) => const SizedBox(),
                                  loading: () => const SizedBox(width: 50, height: 50),
                                ),
                                _buildQuickAction(
                                  icon: Icons.share_outlined,
                                  label: 'Share',
                                  onTap: () => _showNotification(context, 'Listing details link copied to clipboard!'),
                                ),
                              ],
                            ),
                            const Divider(height: 32),

                            // About Section
                            _buildSectionHeader('About'),
                            Text(
                              place.description,
                              style: AppTypography.bodyLg.copyWith(
                                color: AppColors.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Facilities Section
                            _buildSectionHeader('Facilities'),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: place.facilities.map((f) => FacilityChip(facility: f)).toList(),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            // Timings Section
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
                            const SizedBox(height: AppSpacing.lg),

                            // Contact Info Section
                            _buildSectionHeader('Contact Info'),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.phone, color: AppColors.secondary),
                              title: Text(place.contactPhone, style: AppTypography.bodyLg),
                              subtitle: const Text('Phone Number'),
                            ),
                            if (place.contactEmail != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.email, color: AppColors.secondary),
                                title: Text(place.contactEmail!, style: AppTypography.bodyLg),
                                subtitle: const Text('Email Address'),
                              ),
                            const SizedBox(height: AppSpacing.lg),

                            // Need Help Section
                            _buildSectionHeader('Need Help?'),
                            Text(
                              'Find any detail incorrect, outdated, or misleading? Please let us know so we can keep the community verified and correct.',
                              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: CustomOutlinedButton(
                                text: 'Report Incorrect Information',
                                onPressed: () => context.push('/place/${place.id}/report'),
                                icon: Icons.report_problem_outlined,
                                color: AppColors.error,
                              ),
                            ),
                            const Divider(height: 48),

                            // Reviews Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSectionHeader('Reviews'),
                                RatingWidget(
                                  rating: place.rating,
                                  reviewsCount: place.reviewsCount,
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
                              error: (e, s) => const Text('Failed to load reviews'),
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

              // Sticky Bottom CTA Bar
              StickyBottomCta(
                onCallPressed: () => _showNotification(context, 'Calling ${place.contactPhone}...'),
                onDirectionsPressed: () => _showNotification(context, 'Redirecting to maps to ${place.name}...'),
              ),
            ],
          ),
        );
      },
      error: (e, s) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Failed to load place details')),
      ),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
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

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color iconColor = AppColors.onSurfaceVariant,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
