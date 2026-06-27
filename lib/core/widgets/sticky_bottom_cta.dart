import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import 'outlined_button.dart';
import 'primary_button.dart';

class StickyBottomCta extends StatelessWidget {
  final VoidCallback onCallPressed;
  final VoidCallback onDirectionsPressed;
  final String callLabel;
  final String directionsLabel;

  const StickyBottomCta({
    super.key,
    required this.onCallPressed,
    required this.onDirectionsPressed,
    this.callLabel = 'Call Now',
    this.directionsLabel = 'Get Directions',
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomPadding = mediaQuery.padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceContainer, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: directionsLabel,
              onPressed: onDirectionsPressed,
              icon: Icons.directions_outlined,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: PrimaryButton(
              text: callLabel,
              onPressed: onCallPressed,
              icon: Icons.phone,
            ),
          ),
        ],
      ),
    );
  }
}
