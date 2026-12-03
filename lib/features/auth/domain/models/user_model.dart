class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final double currentWeightKg;
  final double targetWeightKg;
  final double heightCm;
  final int dailyCalorieTarget;
  final int consumedCalories;
  final int proteinTargetGrams;
  final int consumedProteinGrams;
  final int carbsTargetGrams;
  final int consumedCarbsGrams;
  final int fatsTargetGrams;
  final int consumedFatsGrams;
  final double waterIntakeLiters;
  final double waterTargetLiters;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.heightCm,
    required this.dailyCalorieTarget,
    required this.consumedCalories,
    required this.proteinTargetGrams,
    required this.consumedProteinGrams,
    required this.carbsTargetGrams,
    required this.consumedCarbsGrams,
    required this.fatsTargetGrams,
    required this.consumedFatsGrams,
    required this.waterIntakeLiters,
    required this.waterTargetLiters,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    double? currentWeightKg,
    double? targetWeightKg,
    double? heightCm,
    int? dailyCalorieTarget,
    int? consumedCalories,
    int? proteinTargetGrams,
    int? consumedProteinGrams,
    int? carbsTargetGrams,
    int? consumedCarbsGrams,
    int? fatsTargetGrams,
    int? consumedFatsGrams,
    double? waterIntakeLiters,
    double? waterTargetLiters,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      heightCm: heightCm ?? this.heightCm,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      consumedCalories: consumedCalories ?? this.consumedCalories,
      proteinTargetGrams: proteinTargetGrams ?? this.proteinTargetGrams,
      consumedProteinGrams: consumedProteinGrams ?? this.consumedProteinGrams,
      carbsTargetGrams: carbsTargetGrams ?? this.carbsTargetGrams,
      consumedCarbsGrams: consumedCarbsGrams ?? this.consumedCarbsGrams,
      fatsTargetGrams: fatsTargetGrams ?? this.fatsTargetGrams,
      consumedFatsGrams: consumedFatsGrams ?? this.consumedFatsGrams,
      waterIntakeLiters: waterIntakeLiters ?? this.waterIntakeLiters,
      waterTargetLiters: waterTargetLiters ?? this.waterTargetLiters,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? json['avatar_url'] as String? ?? '',
      currentWeightKg: (json['currentWeightKg'] ?? json['current_weight_kg'] as num?)?.toDouble() ?? 0,
      targetWeightKg: (json['targetWeightKg'] ?? json['target_weight_kg'] as num?)?.toDouble() ?? 0,
      heightCm: (json['heightCm'] ?? json['height_cm'] as num?)?.toDouble() ?? 0,
      dailyCalorieTarget: (json['dailyCalorieTarget'] ?? json['daily_calorie_target'] as num?)?.toInt() ?? 0,
      consumedCalories: (json['consumedCalories'] ?? json['consumed_calories'] as num?)?.toInt() ?? 0,
      proteinTargetGrams: (json['proteinTargetGrams'] ?? json['protein_target_grams'] as num?)?.toInt() ?? 0,
      consumedProteinGrams: (json['consumedProteinGrams'] ?? json['consumed_protein_grams'] as num?)?.toInt() ?? 0,
      carbsTargetGrams: (json['carbsTargetGrams'] ?? json['carbs_target_grams'] as num?)?.toInt() ?? 0,
      consumedCarbsGrams: (json['consumedCarbsGrams'] ?? json['consumed_carbs_grams'] as num?)?.toInt() ?? 0,
      fatsTargetGrams: (json['fatsTargetGrams'] ?? json['fats_target_grams'] as num?)?.toInt() ?? 0,
      consumedFatsGrams: (json['consumedFatsGrams'] ?? json['consumed_fats_grams'] as num?)?.toInt() ?? 0,
      waterIntakeLiters: (json['waterIntakeLiters'] ?? json['water_intake_liters'] as num?)?.toDouble() ?? 0,
      waterTargetLiters: (json['waterTargetLiters'] ?? json['water_target_liters'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'currentWeightKg': currentWeightKg,
      'targetWeightKg': targetWeightKg,
      'heightCm': heightCm,
      'dailyCalorieTarget': dailyCalorieTarget,
      'consumedCalories': consumedCalories,
      'proteinTargetGrams': proteinTargetGrams,
      'consumedProteinGrams': consumedProteinGrams,
      'carbsTargetGrams': carbsTargetGrams,
      'consumedCarbsGrams': consumedCarbsGrams,
      'fatsTargetGrams': fatsTargetGrams,
      'consumedFatsGrams': consumedFatsGrams,
      'waterIntakeLiters': waterIntakeLiters,
      'waterTargetLiters': waterTargetLiters,
    };
  }
}
