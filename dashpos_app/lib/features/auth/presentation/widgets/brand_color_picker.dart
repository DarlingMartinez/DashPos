import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Selector visual de colores de marca para Onboarding y Settings (R-22).
class BrandColorPicker extends StatelessWidget {
  const BrandColorPicker({
    super.key,
    required this.label,
    required this.swatches,
    required this.selectedHex,
    required this.fallbackColor,
    required this.onSelected,
  });

  final String label;
  final List<String> swatches;
  final String selectedHex;
  final Color fallbackColor;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 8),
            Text(
              selectedHex,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: swatches.map((hex) {
            final color = AppColors.resolveBrandColor(hex, fallbackColor);
            final isSelected = selectedHex.toUpperCase() == hex.toUpperCase();
            return InkWell(
              onTap: () => onSelected(hex),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.border,
                    width: isSelected ? 2.5 : 1,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: AppColors.surface,
                        size: 18,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
