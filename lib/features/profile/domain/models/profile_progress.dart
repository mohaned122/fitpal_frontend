import '../../../progress/domain/models/progress_record.dart';

class ProfileProgress {
  final int workoutsCompleted;
  final int totalDurationMinutes;
  final DateTime? lastCompletedAt;
  final List<WeeklyActivitySummary> weeklyActivity;

  const ProfileProgress({
    required this.workoutsCompleted,
    required this.totalDurationMinutes,
    required this.weeklyActivity,
    this.lastCompletedAt,
  });

  factory ProfileProgress.fromJson(Map<String, dynamic> json) {
    final activity = json['weekly_activity'] as List<dynamic>? ?? const [];
    return ProfileProgress(
      workoutsCompleted: (json['workouts_completed'] as num?)?.toInt() ?? 0,
      totalDurationMinutes:
          (json['total_duration_minutes'] as num?)?.toInt() ?? 0,
      lastCompletedAt: DateTime.tryParse(
        json['last_completed_at'] as String? ?? '',
      ),
      weeklyActivity: activity
          .whereType<Map<String, dynamic>>()
          .map(WeeklyActivitySummary.fromJson)
          .toList(),
    );
  }
}

class WaterIntakeLog {
  final String date;
  final double liters;

  const WaterIntakeLog({required this.date, required this.liters});

  factory WaterIntakeLog.fromJson(Map<String, dynamic> json) {
    return WaterIntakeLog(
      date: json['logged_on'] as String? ?? '',
      liters: (json['total_liters'] as num?)?.toDouble() ?? 0,
    );
  }
}
