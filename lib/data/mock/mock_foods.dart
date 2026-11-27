import '../../features/nutrition/domain/models/food_item.dart';

class MockFoods {
  static final List<FoodItem> todayFoods = [
    const FoodItem(
      id: 'f_1',
      name: 'Oatmeal with Berries & Honey',
      calories: 350,
      proteinGrams: 12.0,
      carbsGrams: 58.0,
      fatsGrams: 6.0,
      servingSize: '1 bowl (250g)',
      mealType: MealType.breakfast,
      imageUrl:
          'https://images.unsplash.com/photo-1517673400267-0251440c45dc?q=80&w=400&auto=format&fit=crop',
    ),
    const FoodItem(
      id: 'f_2',
      name: 'Grilled Chicken Breast Salad',
      calories: 480,
      proteinGrams: 45.0,
      carbsGrams: 20.0,
      fatsGrams: 14.0,
      servingSize: '1 plate (350g)',
      mealType: MealType.lunch,
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=400&auto=format&fit=crop',
    ),
    const FoodItem(
      id: 'f_3',
      name: 'Whey Protein Shake',
      calories: 180,
      proteinGrams: 30.0,
      carbsGrams: 5.0,
      fatsGrams: 3.0,
      servingSize: '1 scoop with water',
      mealType: MealType.snack,
      imageUrl:
          'https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?q=80&w=400&auto=format&fit=crop',
    ),
    const FoodItem(
      id: 'f_4',
      name: 'Greek Yogurt with Almonds',
      calories: 240,
      proteinGrams: 18.0,
      carbsGrams: 12.0,
      fatsGrams: 12.0,
      servingSize: '200g',
      mealType: MealType.snack,
      imageUrl:
          'https://images.unsplash.com/photo-1488477181946-6428a0291777?q=80&w=400&auto=format&fit=crop',
    ),
  ];
}
