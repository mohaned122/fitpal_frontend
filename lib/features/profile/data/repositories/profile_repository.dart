import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../progress/domain/models/progress_record.dart';
import '../../domain/models/profile_progress.dart';
import '../../domain/models/user_profile.dart';

String _dateKey([DateTime? value]) {
  final date = value ?? DateTime.now();
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

abstract class ProfileRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile(UserProfile profile);
  Future<ProfileProgress> getProgress();
  Future<List<WeightRecord>> getWeightHistory();
  Future<WeightRecord> addWeightRecord(double weightKg);
  Future<WaterIntakeLog> getWaterIntake({DateTime? date});
  Future<WaterIntakeLog> recordWaterIntake(double amountLiters);
}

class ApiProfileRepository implements ProfileRepository {
  final ApiClient _apiClient;

  ApiProfileRepository(this._apiClient);

  @override
  Future<UserProfile> getProfile() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.profileMe,
    );
    return UserProfile.fromJson(response.data ?? {});
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final response = await _apiClient.dio.put<Map<String, dynamic>>(
      ApiEndpoints.profileMe,
      data: profile.toJson(),
    );
    return UserProfile.fromJson(response.data ?? {});
  }

  @override
  Future<ProfileProgress> getProgress() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.profileProgress,
    );
    return ProfileProgress.fromJson(response.data ?? {});
  }

  @override
  Future<List<WeightRecord>> getWeightHistory() async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      ApiEndpoints.weightHistory,
    );
    final rawList = response.data ?? [];
    return rawList.map((item) {
      final json = item as Map<String, dynamic>;
      return WeightRecord(
        date: DateTime.parse(json['measured_on'] as String),
        weightKg: (json['weight_kg'] as num).toDouble(),
      );
    }).toList();
  }

  @override
  Future<WeightRecord> addWeightRecord(double weightKg) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.weightHistory,
      data: {'weight_kg': weightKg, 'measured_on': _dateKey()},
    );
    final data = response.data ?? {};
    return WeightRecord(
      date: DateTime.parse(data['measured_on'] as String),
      weightKg: (data['weight_kg'] as num).toDouble(),
    );
  }

  @override
  Future<WaterIntakeLog> getWaterIntake({DateTime? date}) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.water,
      queryParameters: {'logged_on': _dateKey(date)},
    );
    return WaterIntakeLog.fromJson(response.data ?? {});
  }

  @override
  Future<WaterIntakeLog> recordWaterIntake(double amountLiters) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.water,
      data: {'amount_liters': amountLiters, 'logged_on': _dateKey()},
    );
    return WaterIntakeLog.fromJson(response.data ?? {});
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ApiProfileRepository(ref.watch(apiClientProvider));
});

final userProfileProvider = FutureProvider<UserProfile>((ref) async {
  return ref.watch(profileRepositoryProvider).getProfile();
});

final profileProgressProvider = FutureProvider<ProfileProgress>((ref) async {
  return ref.watch(profileRepositoryProvider).getProgress();
});

final waterIntakeProvider = FutureProvider<WaterIntakeLog>((ref) async {
  return ref.watch(profileRepositoryProvider).getWaterIntake();
});
