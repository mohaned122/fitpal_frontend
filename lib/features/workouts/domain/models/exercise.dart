enum ExerciseDifficulty { beginner, intermediate, advanced }

class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final ExerciseDifficulty difficulty;
  final String equipment;
  final int sets;
  final int repetitions;
  final int durationMinutes;
  final int estimatedCaloriesBurned;
  final String imageUrl;
  final String description;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.difficulty,
    required this.equipment,
    required this.sets,
    required this.repetitions,
    required this.durationMinutes,
    required this.estimatedCaloriesBurned,
    required this.imageUrl,
    required this.description,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: json['muscleGroup'] as String,
      difficulty: ExerciseDifficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => ExerciseDifficulty.intermediate,
      ),
      equipment: json['equipment'] as String,
      sets: json['sets'] as int,
      repetitions: json['repetitions'] as int,
      durationMinutes: json['durationMinutes'] as int,
      estimatedCaloriesBurned: json['estimatedCaloriesBurned'] as int,
      imageUrl: json['imageUrl'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'difficulty': difficulty.name,
      'equipment': equipment,
      'sets': sets,
      'repetitions': repetitions,
      'durationMinutes': durationMinutes,
      'estimatedCaloriesBurned': estimatedCaloriesBurned,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}

class WorkoutPlan {
  final String id;
  final String title;
  final String category;
  final int durationMinutes;
  final int totalCaloriesBurned;
  final List<Exercise> exercises;
  final String coverImageUrl;

  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.category,
    required this.durationMinutes,
    required this.totalCaloriesBurned,
    required this.exercises,
    required this.coverImageUrl,
  });
}
