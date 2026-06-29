import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';

/// Screen displayed after a successful report submission.
/// Directs the user back to the originating accommodation details page.
class ReportSuccessScreen extends StatelessWidget {
  final String accommodationId;

  const ReportSuccessScreen({
    super.key,
    required this.accommodationId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Success checkmark animation container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7), // Light green M3 success tint
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 64,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Thank You!',
                style: AppTypography.displayMd.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your report has been successfully submitted. Our admin team will review this information and update the stay details shortly.',
                style: AppTypography.bodyLg.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Back to Stay Details',
                  onPressed: () {
                    if (accommodationId.isNotEmpty) {
                      context.go('/place/$accommodationId');
                    } else {
                      context.go('/home');
                    }
                  },
                  icon: Icons.arrow_back,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
