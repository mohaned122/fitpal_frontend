import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/models/food_item.dart';

class FoodDetailsDialog extends StatelessWidget {
  final FoodItem foodItem;

  const FoodDetailsDialog({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.restaurant,
                size: 40,
                color: AppColors.textMutedDark,
              ),
            ),
            const SizedBox(height: 16),
            Text(foodItem.name, style: AppTextStyles.titleLarge()),
            const SizedBox(height: 4),
            Text(
              'Serving size: ${foodItem.servingSize}',
              style: AppTextStyles.bodyMedium(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.darkBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNutrientStat(
                    'Calories',
                    '${foodItem.calories}',
                    AppColors.calories,
                  ),
                  _buildNutrientStat(
                    'Protein',
                    '${foodItem.proteinGrams}g',
                    AppColors.protein,
                  ),
                  _buildNutrientStat(
                    'Carbs',
                    '${foodItem.carbsGrams}g',
                    AppColors.carbs,
                  ),
                  _buildNutrientStat(
                    'Fats',
                    '${foodItem.fatsGrams}g',
                    AppColors.fats,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkSurfaceVariant,
                  foregroundColor: AppColors.textPrimaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondaryDark,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
