import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/food_item.dart';

String _dateKey([DateTime? value]) {
  final date = value ?? DateTime.now();
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

abstract class NutritionRepository {
  Future<List<FoodItem>> getTodayFoods({DateTime? date});
  Future<void> addFoodItem(FoodItem item);
  Future<NutritionPlan> generateNutritionPlan({
    required List<String> dietaryPreferences,
    required List<String> foodRestrictions,
  });
  Future<List<NutritionPlan>> getNutritionPlans();
}

class ApiNutritionRepository implements NutritionRepository {
  final ApiClient _apiClient;

  ApiNutritionRepository(this._apiClient);

  @override
  Future<List<FoodItem>> getTodayFoods({DateTime? date}) async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      ApiEndpoints.nutritionLogs,
      queryParameters: {'logged_on': _dateKey(date)},
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(FoodItem.fromJson)
        .toList();
  }

  @override
  Future<void> addFoodItem(FoodItem item) async {
    await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.nutritionLogs,
      data: item.toJson(loggedOn: _dateKey()),
    );
  }

  @override
  Future<NutritionPlan> generateNutritionPlan({
    required List<String> dietaryPreferences,
    required List<String> foodRestrictions,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.nutritionGenerate,
      data: {
        'dietary_preferences': dietaryPreferences,
        'food_restrictions': foodRestrictions,
      },
    );
    return NutritionPlan.fromJson(response.data ?? {});
  }

  @override
  Future<List<NutritionPlan>> getNutritionPlans() async {
    final response = await _apiClient.dio.get<List<dynamic>>(ApiEndpoints.nutrition);
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(NutritionPlan.fromJson)
        .toList();
  }
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return ApiNutritionRepository(ref.watch(apiClientProvider));
});

final todayFoodsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.getTodayFoods();
});

final nutritionPlansProvider = FutureProvider<List<NutritionPlan>>((ref) async {
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.getNutritionPlans();
});
