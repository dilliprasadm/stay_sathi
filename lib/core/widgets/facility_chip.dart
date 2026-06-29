import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/app_dimensions.dart';
import '../../models/facility.dart';

class FacilityChip extends StatelessWidget {
  final Facility facility;

  const FacilityChip({
    super.key,
    required this.facility,
  });

  IconData _getIconData(String name) {
    switch (name.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'local_parking':
      case 'parking':
        return Icons.local_parking;
      case 'restaurant':
      case 'meals':
        return Icons.restaurant;
      case 'hot_tub':
      case 'hot_water':
        return Icons.hot_tub_outlined;
      case 'ac_unit':
      case 'ac':
        return Icons.ac_unit;
      case 'power':
        return Icons.power;
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.ms, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border.all(color: AppColors.surfaceContainer, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIconData(facility.iconName),
            size: AppDimensions.iconSm,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            facility.name,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
