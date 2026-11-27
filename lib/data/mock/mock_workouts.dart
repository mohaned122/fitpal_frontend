import '../../features/workouts/domain/models/exercise.dart';

class MockWorkouts {
  static final Exercise todaysPrimaryExercise = const Exercise(
    id: 'ex_1',
    name: 'Barbell Bench Press',
    muscleGroup: 'Chest & Triceps',
    difficulty: ExerciseDifficulty.intermediate,
    equipment: 'Barbell & Bench',
    sets: 4,
    repetitions: 10,
    durationMinutes: 20,
    estimatedCaloriesBurned: 180,
    imageUrl:
        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?q=80&w=400&auto=format&fit=crop',
    description:
      'Lay flat on the bench, grip the barbell slightly wider than shoulder-width, lower smoothly to mid-chest, and press explosively upwards.',
  );

  static final WorkoutPlan todayWorkoutPlan = WorkoutPlan(
    id: 'wp_1',
    title: 'Upper Body Power & Hypertrophy',
    category: 'Strength Training',
    durationMinutes: 45,
    totalCaloriesBurned: 420,
    coverImageUrl:
        'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=600&auto=format&fit=crop',
    exercises: [
      todaysPrimaryExercise,
      const Exercise(
        id: 'ex_2',
        name: 'Incline Dumbbell Press',
        muscleGroup: 'Upper Chest',
        difficulty: ExerciseDifficulty.intermediate,
        equipment: 'Dumbbells',
        sets: 3,
        repetitions: 12,
        durationMinutes: 15,
        estimatedCaloriesBurned: 130,
        imageUrl:
            'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?q=80&w=400&auto=format&fit=crop',
        description: 'Set bench to 30-45 degree incline. Press dumbbells upwards focusing on upper chest contraction.',
      ),
      const Exercise(
        id: 'ex_3',
        name: 'Cable Tricep Pushdowns',
        muscleGroup: 'Triceps',
        difficulty: ExerciseDifficulty.beginner,
        equipment: 'Cable Machine',
        sets: 4,
        repetitions: 15,
        durationMinutes: 10,
        estimatedCaloriesBurned: 90,
        imageUrl:
            'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=400&auto=format&fit=crop',
        description: 'Keep elbows pinned to your sides while pushing the rope attachment down towards your thighs.',
      ),
    ],
  );
}
