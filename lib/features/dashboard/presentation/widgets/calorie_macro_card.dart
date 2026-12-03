import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class CalorieMacroCard extends StatelessWidget {
  final int consumedCalories;
  final int targetCalories;
  final int consumedProtein;
  final int targetProtein;
  final int consumedCarbs;
  final int targetCarbs;
  final int consumedFats;
  final int targetFats;

  const CalorieMacroCard({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
    required this.consumedProtein,
    required this.targetProtein,
    required this.consumedCarbs,
    required this.targetCarbs,
    required this.consumedFats,
    required this.targetFats,
  });

  @override
  Widget build(BuildContext context) {
    final calorieRatio = targetCalories > 0
        ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
        : 0.0;
    final remainingCalories = targetCalories - consumedCalories;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Nutrition Overview', style: AppTextStyles.titleMedium()),
              Text(
                targetCalories > 0
                    ? '$remainingCalories kcal left'
                    : 'No plan target yet',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              // Circular progress for total calories
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: calorieRatio,
                      strokeWidth: 10,
                      backgroundColor: AppColors.darkSurfaceVariant,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.calories,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$consumedCalories',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryDark,
                          ),
                        ),
                        Text(
                          targetCalories > 0
                              ? '/ $targetCalories\nkcal'
                              : 'kcal logged',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondaryDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // Macro bars
              Expanded(
                child: Column(
                  children: [
                    _buildMacroRow(
                      'Protein',
                      '$consumedProtein / ${targetProtein}g',
                      targetProtein > 0 ? consumedProtein / targetProtein : 0,
                      AppColors.protein,
                    ),
                    const SizedBox(height: 10),
                    _buildMacroRow(
                      'Carbs',
                      '$consumedCarbs / ${targetCarbs}g',
                      targetCarbs > 0 ? consumedCarbs / targetCarbs : 0,
                      AppColors.carbs,
                    ),
                    const SizedBox(height: 10),
                    _buildMacroRow(
                      'Fats',
                      '$consumedFats / ${targetFats}g',
                      targetFats > 0 ? consumedFats / targetFats : 0,
                      AppColors.fats,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroRow(
    String name,
    String valueStr,
    double ratio,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: AppColors.textPrimaryDark,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
            Text(
              valueStr,
              style: const TextStyle(
                color: AppColors.textSecondaryDark,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.darkSurfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
