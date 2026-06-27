import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/review_card.dart';
import '../../../../data/repositories/review_repository.dart';
import '../../../place_details/presentation/providers/place_details_providers.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  final String id;

  const ReviewsScreen({
    super.key,
    required this.id,
  });

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  final _commentController = TextEditingController();
  double _userRating = 5.0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _openAddReviewDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.marginMobile,
                AppSpacing.lg,
                AppSpacing.marginMobile,
                AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Write a Review',
                    style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Tap stars to select rating:',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (index) {
                      final starValue = index + 1.0;
                      return IconButton(
                        icon: Icon(
                          _userRating >= starValue ? Icons.star_rounded : Icons.star_border_rounded,
                          color: const Color(0xFFFFB300),
                          size: 36,
                        ),
                        onPressed: () {
                          setModalState(() {
                            _userRating = starValue;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _commentController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Share your experience staying here (cleanliness, rules, hospitality)...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'Submit Review',
                      onPressed: () async {
                        if (_commentController.text.trim().isEmpty) return;

                        final repository = ref.read(reviewRepositoryProvider);
                        await repository.addReview(
                          accommodationId: widget.id,
                          username: 'Visitor (You)',
                          rating: _userRating,
                          comment: _commentController.text.trim(),
                        );

                        // Clear and close
                        _commentController.clear();
                        _userRating = 5.0;
                        
                        if (mounted) {
                          ref.invalidate(placeReviewsProvider(widget.id));
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Review submitted successfully!'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(placeReviewsProvider(widget.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Guest Reviews',
          style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: reviewsAsync.when(
        data: (reviews) {
          final totalReviews = reviews.length;
          final averageRating = totalReviews > 0
              ? reviews.map((r) => r.rating).reduce((a, b) => a + b) / totalReviews
              : 0.0;

          return Column(
            children: [
              // Ratings Summary Board
              Container(
                padding: const EdgeInsets.all(AppSpacing.marginMobile),
                color: AppColors.surfaceContainerLowest,
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          averageRating == 0.0 ? 'New' : averageRating.toStringAsFixed(1),
                          style: AppTypography.displayMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                            fontSize: 48,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: List.generate(5, (index) {
                            final filled = index < averageRating.floor();
                            return Icon(
                              filled ? Icons.star_rounded : Icons.star_border_rounded,
                              color: const Color(0xFFFFB300),
                              size: 16,
                            );
                          }),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalReviews Reviews',
                          style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      child: Column(
                        children: List.generate(5, (index) {
                          final score = 5 - index;
                          final count = reviews.where((r) => r.rating.round() == score).length;
                          final pct = totalReviews > 0 ? count / totalReviews : 0.0;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 12,
                                  child: Text(
                                    score.toString(),
                                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: pct,
                                      minHeight: 6,
                                      backgroundColor: AppColors.surfaceContainer,
                                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Reviews list
              Expanded(
                child: reviews.isEmpty
                    ? Center(
                        child: Text(
                          'No reviews yet. Be the first to share!',
                          style: AppTypography.bodyLg.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.marginMobile),
                        itemCount: reviews.length,
                        itemBuilder: (context, index) {
                          final item = reviews[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: ReviewCard(review: item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        error: (e, s) => const Center(child: Text('Failed to load reviews')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.rate_review),
        label: const Text('Add Review'),
        onPressed: _openAddReviewDialog,
      ),
    );
  }
}
