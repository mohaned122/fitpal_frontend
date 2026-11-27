import '../../features/auth/domain/models/user_model.dart';

class MockUsers {
  static const UserModel currentUser = UserModel(
    id: 'usr_101',
    name: 'Alex Rivera',
    email: 'alex.rivera@example.com',
    avatarUrl:
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=400&auto=format&fit=crop',
    currentWeightKg: 74.5,
    targetWeightKg: 70.0,
    heightCm: 178.0,
    dailyCalorieTarget: 2200,
    consumedCalories: 1450,
    proteinTargetGrams: 150,
    consumedProteinGrams: 110,
    carbsTargetGrams: 220,
    consumedCarbsGrams: 140,
    fatsTargetGrams: 70,
    consumedFatsGrams: 45,
    waterIntakeLiters: 2.1,
    waterTargetLiters: 3.0,
  );
}
