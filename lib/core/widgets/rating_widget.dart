import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final int? reviewsCount;
  final double iconSize;
  final TextStyle? textStyle;

  const RatingWidget({
    super.key,
    required this.rating,
    this.reviewsCount,
    this.iconSize = 16.0,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.star_rounded,
          color: const Color(0xFFFFB300), // Amber star
          size: iconSize,
        ),
        const SizedBox(width: 4),
        Text(
          rating == 0.0 ? 'New' : rating.toStringAsFixed(1),
          style: textStyle ??
              AppTypography.labelLg.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
        ),
        if (reviewsCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewsCount)',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }
}
