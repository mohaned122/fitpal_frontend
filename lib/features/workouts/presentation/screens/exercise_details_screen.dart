import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/models/exercise.dart';

class ExerciseDetailsScreen extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailsScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: exercise.imageUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 220,
                    color: AppColors.darkSurfaceVariant,
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 220,
                    color: AppColors.darkSurfaceVariant,
                    child: const Icon(Icons.fitness_center, size: 48, color: AppColors.textMutedDark),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(exercise.name, style: AppTextStyles.displayLarge().copyWith(fontSize: 24)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      exercise.difficulty.name.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                'Target Muscle: ${exercise.muscleGroup}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),

              // Metrics Grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetric('Sets', '${exercise.sets}'),
                    _buildMetric('Reps', '${exercise.repetitions}'),
                    _buildMetric('Time', '${exercise.durationMinutes} mins'),
                    _buildMetric('Calories', '${exercise.estimatedCaloriesBurned} kcal'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('Equipment Required', style: AppTextStyles.titleMedium()),
              const SizedBox(height: 8),
              Text(
                exercise.equipment,
                style: AppTextStyles.bodyMedium(),
              ),
              const SizedBox(height: 20),

              Text('Instructions & Form Tips', style: AppTextStyles.titleMedium()),
              const SizedBox(height: 8),
              Text(
                exercise.description,
                style: AppTextStyles.bodyLarge().copyWith(
                  height: 1.5,
                  color: AppColors.textSecondaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMutedDark,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
