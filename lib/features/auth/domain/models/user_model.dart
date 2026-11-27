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

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String,
      currentWeightKg: (json['currentWeightKg'] as num).toDouble(),
      targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
      heightCm: (json['heightCm'] as num).toDouble(),
      dailyCalorieTarget: json['dailyCalorieTarget'] as int,
      consumedCalories: json['consumedCalories'] as int,
      proteinTargetGrams: json['proteinTargetGrams'] as int,
      consumedProteinGrams: json['consumedProteinGrams'] as int,
      carbsTargetGrams: json['carbsTargetGrams'] as int,
      consumedCarbsGrams: json['consumedCarbsGrams'] as int,
      fatsTargetGrams: json['fatsTargetGrams'] as int,
      consumedFatsGrams: json['consumedFatsGrams'] as int,
      waterIntakeLiters: (json['waterIntakeLiters'] as num).toDouble(),
      waterTargetLiters: (json['waterTargetLiters'] as num).toDouble(),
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
