import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/app_dimensions.dart';
import '../../models/category.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    this.isSelected = false,
    required this.onTap,
  });

  IconData _getIconData(String id) {
    switch (id) {
      case 'dharamshalas':
        return Icons.hotel_outlined;
      case 'temple_stays':
        return Icons.gavel_outlined; // Or custom
      case 'ashrams':
        return Icons.spa_outlined;
      case 'pgs':
        return Icons.home_work_outlined;
      case 'hostels':
        return Icons.group_outlined;
      case 'dormitories':
        return Icons.single_bed_outlined;
      case 'guest_houses':
        return Icons.bungalow_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.ms),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.65),
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.08 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIconData(category.id),
              color: isSelected ? Colors.white : AppColors.primary,
              size: AppDimensions.iconSm + 4,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              category.title,
              style: AppTypography.labelLg.copyWith(
                color: isSelected ? Colors.white : AppColors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
