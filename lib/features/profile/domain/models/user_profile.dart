class UserProfile {
  final String? id;
  final String? userId;
  final String? fullName;
  final int? age;
  final String? gender;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final String? fitnessGoal;
  final String? activityLevel;
  final String? experienceLevel;
  final List<String>? trainingEquipment;
  final List<String>? workoutPreferences;
  final List<String>? dietaryPreferences;
  final bool onboardingComplete;

  const UserProfile({
    this.id,
    this.userId,
    this.fullName,
    this.age,
    this.gender,
    this.heightCm,
    this.currentWeightKg,
    this.targetWeightKg,
    this.fitnessGoal,
    this.activityLevel,
    this.experienceLevel,
    this.trainingEquipment,
    this.workoutPreferences,
    this.dietaryPreferences,
    this.onboardingComplete = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final equipment = json['training_equipment'];
    final workouts = json['workout_preferences'];
    final diet = json['dietary_preferences'];
    return UserProfile(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      fullName: json['full_name'] as String?,
      age: (json['age'] as num?)?.toInt(),
      gender: json['gender'] as String?,
      heightCm: (json['height'] as num?)?.toDouble(),
      currentWeightKg: (json['weight'] as num?)?.toDouble(),
      targetWeightKg: (json['target_weight'] as num?)?.toDouble(),
      fitnessGoal: json['fitness_goal'] as String?,
      activityLevel: json['activity_level'] as String?,
      experienceLevel: json['experience_level'] as String?,
      trainingEquipment: equipment is List
          ? equipment.whereType<String>().toList()
          : null,
      workoutPreferences: workouts is List
          ? workouts.whereType<String>().toList()
          : null,
      dietaryPreferences:
          diet is List ? diet.whereType<String>().toList() : null,
      onboardingComplete: json['onboarding_complete'] as bool? ??
          (json['age'] != null &&
              json['height'] != null &&
              json['weight'] != null &&
              json['fitness_goal'] != null &&
              json['experience_level'] != null &&
              json['activity_level'] != null &&
              equipment is List &&
              workouts is List &&
              diet is List),
    );
  }

  Map<String, dynamic> toJson() => {
    if (fullName != null) 'full_name': fullName,
    if (age != null) 'age': age,
    if (gender != null) 'gender': gender,
    if (heightCm != null) 'height': heightCm,
    if (currentWeightKg != null) 'weight': currentWeightKg,
    if (targetWeightKg != null) 'target_weight': targetWeightKg,
    if (fitnessGoal != null) 'fitness_goal': fitnessGoal,
    if (experienceLevel != null) 'experience_level': experienceLevel,
    if (activityLevel != null) 'activity_level': activityLevel,
    if (trainingEquipment != null) 'training_equipment': trainingEquipment,
    if (workoutPreferences != null) 'workout_preferences': workoutPreferences,
    if (dietaryPreferences != null) 'dietary_preferences': dietaryPreferences,
  };
}
