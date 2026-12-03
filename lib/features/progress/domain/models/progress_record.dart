class WeightRecord {
  final DateTime date;
  final double weightKg;

  const WeightRecord({
    required this.date,
    required this.weightKg,
  });
}

class WeeklyActivitySummary {
  final DateTime date;
  final int workoutMinutes;
  final int workoutsCompleted;

  const WeeklyActivitySummary({
    required this.date,
    required this.workoutMinutes,
    required this.workoutsCompleted,
  });

  String get day => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
      [date.weekday - 1];

  factory WeeklyActivitySummary.fromJson(Map<String, dynamic> json) {
    return WeeklyActivitySummary(
      date: DateTime.parse(json['date'] as String),
      workoutMinutes: (json['workout_minutes'] as num?)?.toInt() ?? 0,
      workoutsCompleted: (json['workouts_completed'] as num?)?.toInt() ?? 0,
    );
  }
}
