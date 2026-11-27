import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/mock/mock_workouts.dart';
import '../../domain/models/exercise.dart';

abstract class WorkoutRepository {
  Future<WorkoutPlan> getTodayWorkoutPlan();
  Future<List<Exercise>> getAllExercises();
}

class MockWorkoutRepository implements WorkoutRepository {
  @override
  Future<WorkoutPlan> getTodayWorkoutPlan() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return MockWorkouts.todayWorkoutPlan;
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockWorkouts.todayWorkoutPlan.exercises;
  }
}

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return MockWorkoutRepository();
});

final todayWorkoutProvider = FutureProvider<WorkoutPlan>((ref) async {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository.getTodayWorkoutPlan();
});
