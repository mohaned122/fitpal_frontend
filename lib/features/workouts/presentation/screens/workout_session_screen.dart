import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../progress/data/repositories/progress_repository.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/workout_repository.dart';
import '../../domain/models/exercise.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final WorkoutPlan workoutPlan;

  const WorkoutSessionScreen({super.key, required this.workoutPlan});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  int _elapsedSeconds = 0;
  Timer? _timer;
  bool _isCompleted = false;
  bool _isSaving = false;
  bool _completionSaved = false;
  String? _completionError;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _handleNextSet() {
    final currentEx = widget.workoutPlan.exercises[_currentExerciseIndex];
    if (_currentSet < currentEx.sets) {
      setState(() {
        _currentSet++;
      });
    } else if (_currentExerciseIndex < widget.workoutPlan.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
        _currentSet = 1;
      });
    } else {
      _timer?.cancel();
      setState(() {
        _isCompleted = true;
      });
      _saveCompletion();
    }
  }

  Future<void> _saveCompletion() async {
    if (_isSaving || _completionSaved) return;
    setState(() {
      _isSaving = true;
      _completionError = null;
    });
    try {
      await ref.read(workoutRepositoryProvider).completeWorkout(
        widget.workoutPlan.id,
        durationMinutes: (_elapsedSeconds ~/ 60).clamp(1, 1440),
      );
      ref.invalidate(allWorkoutsProvider);
      ref.invalidate(todayWorkoutProvider);
      ref.invalidate(workoutProgressProvider);
      ref.invalidate(weeklyActivityProvider);
      ref.invalidate(profileProgressProvider);
      if (mounted) {
        setState(() {
          _isSaving = false;
          _completionSaved = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _completionError =
              'Workout finished, but its completion could not be saved. Check your connection and retry.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCompleted) {
      return _buildCompletionScreen();
    }

    final currentExercise = widget.workoutPlan.exercises[_currentExerciseIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workoutPlan.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timer Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.timer_outlined, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'ELAPSED TIME',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _formatDuration(_elapsedSeconds),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Exercise Counter
              Text(
                'Exercise ${_currentExerciseIndex + 1} of ${widget.workoutPlan.exercises.length}',
                style: AppTextStyles.labelMedium(),
              ),
              const SizedBox(height: 4),
              Text(
                currentExercise.name,
                style: AppTextStyles.displayMedium(),
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 24),

              // Sets Progress Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Column(
                  children: [
                    Text(
                      'SET $_currentSet OF ${currentExercise.sets}',
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${currentExercise.repetitions} Reps',
                      style: AppTextStyles.displayLarge().copyWith(fontSize: 48),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentExercise.instructions,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(),
                    ),
                  ],
                ),
              ),
              const Spacer(),

              PrimaryButton(
                text: _currentSet < currentExercise.sets
                    ? 'Complete Set $_currentSet'
                    : (_currentExerciseIndex < widget.workoutPlan.exercises.length - 1
                        ? 'Next Exercise'
                        : 'Finish Workout 🎉'),
                onPressed: _handleNextSet,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionScreen() {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.primary,
                  size: 72,
                ),
              ),
              const SizedBox(height: 24),
              Text('Workout Completed! 🎉', style: AppTextStyles.displayMedium()),
              const SizedBox(height: 12),
              Text(
                'Great job! You completed ${widget.workoutPlan.title} in ${_formatDuration(_elapsedSeconds)}.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge().copyWith(color: AppColors.textSecondaryDark),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Time Spent', _formatDuration(_elapsedSeconds)),
                    _buildStat('Exercises', '${widget.workoutPlan.exercises.length}'),
                  ],
                ),
              ),
              if (_completionError != null) ...[
                const SizedBox(height: 18),
                Text(
                  _completionError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: 40),
              if (!_completionSaved)
                PrimaryButton(
                  text: _completionError == null
                      ? 'Saving workout…'
                      : 'Retry saving completion',
                  isLoading: _isSaving,
                  onPressed: _isSaving ? null : _saveCompletion,
                )
              else
                PrimaryButton(
                  text: 'Back to Dashboard',
                  onPressed: () => context.go('/dashboard'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondaryDark,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
