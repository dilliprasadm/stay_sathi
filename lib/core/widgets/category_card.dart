import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_typography.dart';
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
            width: 1,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIconData(category.id),
              color: isSelected ? Colors.white : AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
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
