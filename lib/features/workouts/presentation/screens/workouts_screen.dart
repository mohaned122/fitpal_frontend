import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../data/repositories/workout_repository.dart';
import '../../domain/models/exercise.dart';
import 'exercise_details_screen.dart';
import 'generate_workout_screen.dart';
import 'workout_session_screen.dart';

class WorkoutsScreen extends ConsumerWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsAsync = ref.watch(allWorkoutsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Plans'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.accentPurple,
            ),
            tooltip: 'Generate AI Workout',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GenerateWorkoutScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: workoutsAsync.when(
          data: (workouts) {
            if (workouts.isEmpty) {
              return _EmptyWorkouts(
                onGenerate: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GenerateWorkoutScreen(),
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(allWorkoutsProvider),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: workouts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) => _WorkoutCard(
                  workout: workouts[index],
                  onStart: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          WorkoutSessionScreen(workoutPlan: workouts[index]),
                    ),
                  ),
                  onExerciseTap: (exercise) => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExerciseDetailsScreen(exercise: exercise),
                    ),
                  ),
                ),
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => _LoadError(
            message: 'Workout plans could not be loaded.',
            onRetry: () => ref.invalidate(allWorkoutsProvider),
          ),
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutPlan workout;
  final VoidCallback onStart;
  final ValueChanged<Exercise> onExerciseTap;

  const _WorkoutCard({
    required this.workout,
    required this.onStart,
    required this.onExerciseTap,
  });

  @override
  Widget build(BuildContext context) {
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
            children: [
              Expanded(
                child: Text(workout.title, style: AppTextStyles.titleLarge()),
              ),
              Text(
                workout.difficulty,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (workout.description?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(workout.description!, style: AppTextStyles.bodyMedium()),
          ],
          const SizedBox(height: 8),
          Text(
            '${workout.durationMinutes} minutes · ${workout.exercises.length} exercises',
            style: const TextStyle(color: AppColors.textSecondaryDark),
          ),
          const SizedBox(height: 14),
          ...workout.exercises.map(
            (exercise) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.fitness_center,
                color: AppColors.primary,
              ),
              title: Text(exercise.name),
              subtitle: Text(
                '${exercise.sets} sets × ${exercise.repetitions} reps · ${exercise.restSeconds}s rest',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onExerciseTap(exercise),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start workout'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyWorkouts extends StatelessWidget {
  final VoidCallback onGenerate;

  const _EmptyWorkouts({required this.onGenerate});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.fitness_center,
            size: 48,
            color: AppColors.textMutedDark,
          ),
          const SizedBox(height: 12),
          Text('No workout plans yet', style: AppTextStyles.titleMedium()),
          const SizedBox(height: 8),
          Text(
            'Generate a plan based on your fitness profile.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onGenerate,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generate workout'),
          ),
        ],
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
