import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/exercise.dart';

abstract class WorkoutRepository {
  Future<WorkoutPlan?> getTodayWorkoutPlan();
  Future<List<WorkoutPlan>> getWorkouts();
  Future<WorkoutPlan> getWorkoutById(String workoutId);
  Future<WorkoutPlan> generateWorkoutPlan({
    required String? focus,
    required List<String> availableEquipment,
    required int durationMinutes,
  });
  Future<void> deleteWorkout(String workoutId);
  Future<void> completeWorkout(
    String workoutId, {
    required int durationMinutes,
  });
  Future<List<Exercise>> getAllExercises();
}

class ApiWorkoutRepository implements WorkoutRepository {
  final ApiClient _apiClient;

  ApiWorkoutRepository(this._apiClient);

  @override
  Future<WorkoutPlan?> getTodayWorkoutPlan() async {
    final list = await getWorkouts();
    return list.isEmpty ? null : list.first;
  }

  @override
  Future<List<WorkoutPlan>> getWorkouts() async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      ApiEndpoints.workouts,
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WorkoutPlan.fromJson)
        .toList();
  }

  @override
  Future<WorkoutPlan> getWorkoutById(String workoutId) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.workoutDetail(workoutId),
    );
    return WorkoutPlan.fromJson(response.data ?? {});
  }

  @override
  Future<WorkoutPlan> generateWorkoutPlan({
    required String? focus,
    required List<String> availableEquipment,
    required int durationMinutes,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.workoutsGenerate,
      data: {
        'duration_minutes': durationMinutes,
        'focus': focus,
        'equipment': availableEquipment,
      },
    );
    return WorkoutPlan.fromJson(response.data ?? {});
  }

  @override
  Future<void> deleteWorkout(String workoutId) async {
    await _apiClient.dio.delete<void>(ApiEndpoints.workoutDetail(workoutId));
  }

  @override
  Future<void> completeWorkout(
    String workoutId, {
    required int durationMinutes,
  }) async {
    await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.workoutComplete(workoutId),
      data: {'duration_minutes': durationMinutes},
    );
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    final workouts = await getWorkouts();
    return workouts.expand((workout) => workout.exercises).toList();
  }
}

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return ApiWorkoutRepository(ref.watch(apiClientProvider));
});

final todayWorkoutProvider = FutureProvider<WorkoutPlan?>((ref) async {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository.getTodayWorkoutPlan();
});

final allWorkoutsProvider = FutureProvider<List<WorkoutPlan>>((ref) async {
  final repository = ref.watch(workoutRepositoryProvider);
  return repository.getWorkouts();
});
