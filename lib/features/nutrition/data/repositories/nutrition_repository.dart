import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/mock/mock_foods.dart';
import '../../domain/models/food_item.dart';

abstract class NutritionRepository {
  Future<List<FoodItem>> getTodayFoods();
  Future<void> addFoodItem(FoodItem item);
}

class MockNutritionRepository implements NutritionRepository {
  final List<FoodItem> _items = List.from(MockFoods.todayFoods);

  @override
  Future<List<FoodItem>> getTodayFoods() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_items);
  }

  @override
  Future<void> addFoodItem(FoodItem item) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _items.add(item);
  }
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return MockNutritionRepository();
});

final todayFoodsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final repository = ref.watch(nutritionRepositoryProvider);
  return repository.getTodayFoods();
});
