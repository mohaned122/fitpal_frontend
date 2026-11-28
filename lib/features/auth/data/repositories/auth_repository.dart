import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/models/user_model.dart';

class EmailConfirmationPendingException implements Exception {}

abstract class AuthRepository {
  Future<UserModel?> restoreSession();
  Future<UserModel> getCurrentUser();
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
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
      avatarUrl: AppConstants.defaultAvatarUrl,
      currentWeightKg: 0,
      targetWeightKg: 0,
      heightCm: 0,
      dailyCalorieTarget: 2000,
      consumedCalories: 0,
      proteinTargetGrams: 120,
      consumedProteinGrams: 0,
      carbsTargetGrams: 220,
      consumedCarbsGrams: 0,
      fatsTargetGrams: 65,
      consumedFatsGrams: 0,
      waterIntakeLiters: 0,
      waterTargetLiters: 2.5,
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
    final response = await _apiClient.dio.get<Map<String, dynamic>>('auth/me');
    final userId = response.data?['user_id'] as String?;
    final email = await _storage.getUserEmail();
    final name = await _storage.getUserName();
    if (userId == null || email == null) {
      throw const FormatException('Unable to restore the signed-in user');
    }
    await _storage.saveAuthSession(
      accessToken: (await _storage.getAuthToken())!,
      refreshToken: await _storage.getRefreshToken(),
      userId: userId,
      email: email,
      fullName: name ?? email.split('@').first,
    );
    return _user(id: userId, email: email, name: name);
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      'auth/login',
      data: {'email': email, 'password': password},
    );
    return _saveSession(response.data ?? <String, dynamic>{});
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      'auth/signup',
      data: {'full_name': name, 'email': email, 'password': password},
    );
    return _saveSession(
      response.data ?? <String, dynamic>{},
      fallbackName: name,
    );
  }

  @override
  Future<void> logout() => _storage.deleteAuthSession();
}

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw StateError(
    'LocalStorageService must be initialized before the app starts',
  );
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(storage: ref.watch(localStorageServiceProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(localStorageServiceProvider),
  );
});

final currentUserProvider = FutureProvider<UserModel>((ref) async {
  final repository = ref.watch(authRepositoryProvider);
  return repository.getCurrentUser();
});
