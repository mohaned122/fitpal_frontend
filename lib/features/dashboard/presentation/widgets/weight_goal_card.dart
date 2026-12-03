import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class WeightGoalCard extends StatelessWidget {
  final double currentWeight;
  final double targetWeight;

  const WeightGoalCard({
    super.key,
    required this.currentWeight,
    required this.targetWeight,
  });

  @override
  Widget build(BuildContext context) {
    final difference = (currentWeight - targetWeight).abs();

    return Container(
      padding: const EdgeInsets.all(16),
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.monitor_weight_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Weight Goal', style: AppTextStyles.titleMedium()),
                ],
              ),
            ],
          ),
          const SizedBox(width: 0, height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                'Current Weight',
                '${currentWeight.toStringAsFixed(1)} kg',
              ),
              Container(height: 30, width: 1, color: AppColors.darkBorder),
              _buildStatItem(
                'Target Weight',
                '${targetWeight.toStringAsFixed(1)} kg',
              ),
              Container(height: 30, width: 1, color: AppColors.darkBorder),
              _buildStatItem(
                'Difference',
                '${difference.toStringAsFixed(1)} kg',
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium()),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
