import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../nutrition/data/repositories/nutrition_repository.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../domain/models/user_model.dart';

class EmailConfirmationPendingException implements Exception {}

abstract class AuthRepository {
  Future<UserModel?> restoreSession();
  Future<UserModel> getCurrentUser();
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
  Future<void> recoverPassword(String email);
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  final ApiClient _apiClient;
  final LocalStorageService _storage;

  ApiAuthRepository(this._apiClient, this._storage);

  UserModel _user({required String id, required String email, String? name}) {
    final displayName = name?.trim().isNotEmpty == true
        ? name!.trim()
        : email.split('@').first;
    return UserModel(
      id: id,
      name: displayName,
      email: email,
      avatarUrl: '',
      currentWeightKg: 0,
      targetWeightKg: 0,
      heightCm: 0,
      dailyCalorieTarget: 0,
      consumedCalories: 0,
      proteinTargetGrams: 0,
      consumedProteinGrams: 0,
      carbsTargetGrams: 0,
      consumedCarbsGrams: 0,
      fatsTargetGrams: 0,
      consumedFatsGrams: 0,
      waterIntakeLiters: 0,
      waterTargetLiters: 0,
    );
  }

  Future<UserModel> _saveSession(
    Map<String, dynamic> session, {
    String? fallbackName,
  }) async {
    if (session['email_confirmation_required'] == true) {
      throw EmailConfirmationPendingException();
    }
    final accessToken = session['access_token'] as String?;
    final userId = session['user_id'] as String?;
    final email = session['email'] as String?;
    if (accessToken == null || userId == null || email == null) {
      throw const FormatException(
        'Authentication response did not contain a session',
      );
    }

    final fullName = fallbackName ?? email.split('@').first;
    await _storage.saveAuthSession(
      accessToken: accessToken,
      refreshToken: session['refresh_token'] as String?,
      userId: userId,
      email: email,
      fullName: fullName,
    );
    return _user(id: userId, email: email, name: fullName);
  }

  @override
  Future<UserModel?> restoreSession() async {
    final token = await _storage.getAuthToken();
    if (token == null || token.isEmpty) return null;

    final userId = await _storage.getUserId();
    final email = await _storage.getUserEmail();
    final name = await _storage.getUserName();
    if (userId != null && email != null) {
      return _user(id: userId, email: email, name: name);
    }
    return getCurrentUser();
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.authMe,
    );
    final userId = response.data?['user_id'] as String?;
    final email = await _storage.getUserEmail();
    final name = await _storage.getUserName();
    if (userId == null || email == null) {
      throw const FormatException('Unable to restore the signed-in user');
    }
    return _user(id: userId, email: email, name: name);
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return _saveSession(response.data ?? <String, dynamic>{});
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.signup,
      data: {'full_name': name, 'email': email, 'password': password},
    );
    return _saveSession(
      response.data ?? <String, dynamic>{},
      fallbackName: name,
    );
  }

  @override
  Future<void> recoverPassword(String email) async {
    await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.recover,
      data: {'email': email},
    );
  }

  @override
  Future<void> logout() => _storage.deleteAuthSession();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(localStorageServiceProvider),
  );
});

final currentUserProvider = FutureProvider<UserModel>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final user = await authRepository.getCurrentUser();
  final profileRepository = ref.watch(profileRepositoryProvider);
  final nutritionRepository = ref.watch(nutritionRepositoryProvider);
  final profile = await profileRepository.getProfile();
  final waterLog = await profileRepository.getWaterIntake();
  final foods = await nutritionRepository.getTodayFoods();
  final plans = await nutritionRepository.getNutritionPlans();
  final plan = plans.isEmpty ? null : plans.first;

  return UserModel(
    id: user.id,
    name: profile.fullName?.trim().isNotEmpty == true
        ? profile.fullName!.trim()
        : user.name,
    email: user.email,
    avatarUrl: user.avatarUrl,
    currentWeightKg: profile.currentWeightKg ?? 0,
    targetWeightKg: profile.targetWeightKg ?? 0,
    heightCm: profile.heightCm ?? 0,
    dailyCalorieTarget: plan?.calories ?? 0,
    consumedCalories: foods.fold(0, (total, food) => total + food.calories),
    proteinTargetGrams: plan?.protein.round() ?? 0,
    consumedProteinGrams: foods.fold(
      0,
      (total, food) => total + food.proteinGrams.round(),
    ),
    carbsTargetGrams: plan?.carbohydrates.round() ?? 0,
    consumedCarbsGrams: foods.fold(
      0,
      (total, food) => total + food.carbsGrams.round(),
    ),
    fatsTargetGrams: plan?.fats.round() ?? 0,
    consumedFatsGrams: foods.fold(
      0,
      (total, food) => total + food.fatsGrams.round(),
    ),
    waterIntakeLiters: waterLog.liters,
    waterTargetLiters: 0,
  );
});
