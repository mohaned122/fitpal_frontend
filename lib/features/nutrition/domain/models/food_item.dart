enum MealType { breakfast, lunch, dinner, snack }

class FoodItem {
  final String id;
  final String name;
  final int calories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
  final String servingSize;
  final MealType mealType;

  const FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.servingSize,
    required this.mealType,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final mealValue = json['meal_type'] as String? ?? 'snack';
    final mealType = MealType.values.firstWhere(
      (meal) => meal.name == mealValue,
      orElse: () => MealType.snack,
    );
    return FoodItem(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: (json['calories'] as num).toInt(),
      proteinGrams: (json['protein'] as num).toDouble(),
      carbsGrams: (json['carbohydrates'] as num).toDouble(),
      fatsGrams: (json['fats'] as num).toDouble(),
      servingSize: json['serving_size'] as String,
      mealType: mealType,
    );
  }

  Map<String, dynamic> toJson({required String loggedOn}) => {
    'name': name,
    'calories': calories,
    'protein': proteinGrams,
    'carbohydrates': carbsGrams,
    'fats': fatsGrams,
    'serving_size': servingSize,
    'meal_type': mealType.name,
    'logged_on': loggedOn,
  };
}

class NutritionPlan {
  final String id;
  final String title;
  final int calories;
  final double protein;
  final double carbohydrates;
  final double fats;
  final List<String> meals;
  final List<String> recommendations;
  final String disclaimer;

  const NutritionPlan({
    required this.id,
    required this.title,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fats,
    required this.meals,
    required this.recommendations,
    required this.disclaimer,
  });

  factory NutritionPlan.fromJson(Map<String, dynamic> json) {
    final planData = json['plan_data'] as Map<String, dynamic>? ?? {};
    final rawMeals = planData['meals'] as List<dynamic>? ?? const [];
    final meals = rawMeals
        .whereType<Map<String, dynamic>>()
        .map((meal) {
          final foods = (meal['foods'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .join(', ');
          return foods.isEmpty
              ? meal['name'] as String
              : '${meal['name']}: $foods';
        })
        .toList();
    return NutritionPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      calories: (json['calories'] as num).toInt(),
      protein: (json['protein'] as num).toDouble(),
      carbohydrates: (json['carbohydrates'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      meals: meals,
      recommendations: (planData['recommendations'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      disclaimer: json['medical_advice_disclaimer'] as String? ?? '',
    );
  }
}
