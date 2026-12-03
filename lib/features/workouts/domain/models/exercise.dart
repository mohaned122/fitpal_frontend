class Exercise {
  final String name;
  final int sets;
  final String repetitions;
  final int restSeconds;
  final String instructions;

  const Exercise({
    required this.name,
    required this.sets,
    required this.repetitions,
    required this.restSeconds,
    required this.instructions,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    name: json['name'] as String,
    sets: (json['sets'] as num).toInt(),
    repetitions: '${json['repetitions']}',
    restSeconds: (json['rest_seconds'] as num).toInt(),
    instructions: json['instructions'] as String,
  );
}

class WorkoutPlan {
  final String id;
  final String title;
  final String? description;
  final String difficulty;
  final int durationMinutes;
  final List<Exercise> exercises;

  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.durationMinutes,
    required this.exercises,
  });

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    final workoutData = json['workout_data'] as Map<String, dynamic>? ?? {};
    final rawExercises = workoutData['exercises'] as List<dynamic>? ?? const [];
    return WorkoutPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      difficulty: json['difficulty'] as String,
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      exercises: rawExercises
          .whereType<Map<String, dynamic>>()
          .map(Exercise.fromJson)
          .toList(),
    );
  }
}
