import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/mock/mock_progress.dart';
import '../../domain/models/progress_record.dart';

abstract class ProgressRepository {
  Future<List<WeightRecord>> getWeightHistory();
  Future<List<WeeklyActivitySummary>> getWeeklyActivity();
}

class MockProgressRepository implements ProgressRepository {
  @override
  Future<List<WeightRecord>> getWeightHistory() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return MockProgress.weightHistory;
  }

  @override
  Future<List<WeeklyActivitySummary>> getWeeklyActivity() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return MockProgress.weeklySummary;
  }
}

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return MockProgressRepository();
});

final weeklyActivityProvider = FutureProvider<List<WeeklyActivitySummary>>((ref) async {
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getWeeklyActivity();
});

final weightHistoryProvider = FutureProvider<List<WeightRecord>>((ref) async {
  final repository = ref.watch(progressRepositoryProvider);
  return repository.getWeightHistory();
});
