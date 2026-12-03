import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/domain/models/profile_progress.dart';
import '../../domain/models/progress_record.dart';

abstract class ProgressRepository {
  Future<List<WeightRecord>> getWeightHistory();
  Future<WeightRecord> addWeightRecord(double weightKg);
  Future<ProfileProgress> getProgress();
  Future<List<WeeklyActivitySummary>> getWeeklyActivity();
}

class ApiProgressRepository implements ProgressRepository {
  final ProfileRepository _profileRepository;

  ApiProgressRepository(this._profileRepository);

  @override
  Future<List<WeightRecord>> getWeightHistory() =>
      _profileRepository.getWeightHistory();

  @override
  Future<WeightRecord> addWeightRecord(double weightKg) =>
      _profileRepository.addWeightRecord(weightKg);

  @override
  Future<ProfileProgress> getProgress() => _profileRepository.getProgress();

  @override
  Future<List<WeeklyActivitySummary>> getWeeklyActivity() async =>
      (await getProgress()).weeklyActivity;
}

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ApiProgressRepository(ref.watch(profileRepositoryProvider));
});

final weeklyActivityProvider =
    FutureProvider<List<WeeklyActivitySummary>>((ref) async {
      return ref.watch(progressRepositoryProvider).getWeeklyActivity();
    });

final weightHistoryProvider = FutureProvider<List<WeightRecord>>((ref) async {
  return ref.watch(progressRepositoryProvider).getWeightHistory();
});

final workoutProgressProvider = FutureProvider<ProfileProgress>((ref) async {
  return ref.watch(progressRepositoryProvider).getProgress();
});
