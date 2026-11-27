import '../../features/progress/domain/models/progress_record.dart';

class MockProgress {
  static final List<WeightRecord> weightHistory = [
    WeightRecord(date: DateTime.now().subtract(const Duration(days: 28)), weightKg: 77.2),
    WeightRecord(date: DateTime.now().subtract(const Duration(days: 21)), weightKg: 76.5),
    WeightRecord(date: DateTime.now().subtract(const Duration(days: 14)), weightKg: 75.8),
    WeightRecord(date: DateTime.now().subtract(const Duration(days: 7)), weightKg: 75.1),
    WeightRecord(date: DateTime.now(), weightKg: 74.5),
  ];

  static final List<WeeklyActivitySummary> weeklySummary = const [
    WeeklyActivitySummary(day: 'Mon', workoutMinutes: 45, caloriesBurned: 420),
    WeeklyActivitySummary(day: 'Tue', workoutMinutes: 60, caloriesBurned: 550),
    WeeklyActivitySummary(day: 'Wed', workoutMinutes: 30, caloriesBurned: 280),
    WeeklyActivitySummary(day: 'Thu', workoutMinutes: 50, caloriesBurned: 480),
    WeeklyActivitySummary(day: 'Fri', workoutMinutes: 45, caloriesBurned: 410),
    WeeklyActivitySummary(day: 'Sat', workoutMinutes: 75, caloriesBurned: 680),
    WeeklyActivitySummary(day: 'Sun', workoutMinutes: 20, caloriesBurned: 180),
  ];
}
