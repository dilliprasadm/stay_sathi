import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_typography.dart';

class VerifiedBadge extends StatelessWidget {
  final bool showText;

  const VerifiedBadge({
    super.key,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: showText ? 8 : 4,
        vertical: 4,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified,
            color: AppColors.primary,
            size: 14,
          ),
          if (showText) ...[
            const SizedBox(width: 4),
            Text(
              'Verified',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
