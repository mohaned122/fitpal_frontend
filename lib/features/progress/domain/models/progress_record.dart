class WeightRecord {
  final DateTime date;
  final double weightKg;

  const WeightRecord({
    required this.date,
    required this.weightKg,
  });
}

class WeeklyActivitySummary {
  final String day; // Mon, Tue, Wed, Thu, Fri, Sat, Sun
  final int workoutMinutes;
  final int caloriesBurned;

  const WeeklyActivitySummary({
    required this.day,
    required this.workoutMinutes,
    required this.caloriesBurned,
  });
}
