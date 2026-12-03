import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../data/repositories/nutrition_repository.dart';
import '../../domain/models/food_item.dart';
import '../widgets/food_details_dialog.dart';
import '../widgets/food_item_tile.dart';
import 'add_food_screen.dart';
import 'generate_nutrition_screen.dart';

class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  MealType? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final foodsAsync = ref.watch(todayFoodsProvider);
    final plansAsync = ref.watch(nutritionPlansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition Log'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.accentPurple,
            ),
            tooltip: 'Generate AI Meal Plan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GenerateNutritionScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            tooltip: 'Log Food',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddFoodScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: foodsAsync.when(
          data: (foods) {
            final filteredFoods = _selectedCategory == null
                ? foods
                : foods.where((f) => f.mealType == _selectedCategory).toList();

            final totalCalories = foods.fold<int>(
              0,
              (sum, f) => sum + f.calories,
            );
            final totalProtein = foods.fold<double>(
              0,
              (sum, f) => sum + f.proteinGrams,
            );
            final totalCarbs = foods.fold<double>(
              0,
              (sum, f) => sum + f.carbsGrams,
            );
            final totalFats = foods.fold<double>(
              0,
              (sum, f) => sum + f.fatsGrams,
            );
            final latestPlan = plansAsync.asData?.value.firstOrNull;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Today\'s Totals',
                              style: AppTextStyles.titleMedium(),
                            ),
                            Text(
                              latestPlan == null
                                  ? '$totalCalories kcal'
                                  : '$totalCalories / ${latestPlan.calories} kcal',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMacroStat(
                              'Protein',
                              '${totalProtein.toStringAsFixed(0)}g',
                              AppColors.protein,
                            ),
                            _buildMacroStat(
                              'Carbs',
                              '${totalCarbs.toStringAsFixed(0)}g',
                              AppColors.carbs,
                            ),
                            _buildMacroStat(
                              'Fats',
                              '${totalFats.toStringAsFixed(0)}g',
                              AppColors.fats,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  plansAsync.when(
                    data: (plans) {
                      if (plans.isEmpty) return const SizedBox.shrink();
                      final plan = plans.first;
                      return _buildPlanCard(plan);
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (error, stack) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Meal plans could not be loaded.',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(null, 'All Meals'),
                        ...MealType.values.map(
                          (type) =>
                              _buildFilterChip(type, type.name.toUpperCase()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Logged Foods (${filteredFoods.length})',
                        style: AppTextStyles.titleMedium(),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddFoodScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.add,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        label: const Text(
                          'Add Meal',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (filteredFoods.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.no_meals_outlined,
                            size: 48,
                            color: AppColors.textMutedDark,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No foods logged for this category',
                            style: AppTextStyles.bodyMedium(),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredFoods.length,
                      itemBuilder: (context, index) {
                        final food = filteredFoods[index];
                        return FoodItemTile(
                          foodItem: food,
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => FoodDetailsDialog(foodItem: food),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (err, stack) =>
              Center(child: Text('Error loading foods: $err')),
        ),
      ),
    );
  }

  Widget _buildMacroStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondaryDark,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(MealType? type, String label) {
    final isSelected = _selectedCategory == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = type),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.darkSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.darkBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondaryDark,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(NutritionPlan plan) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your latest meal plan', style: AppTextStyles.titleMedium()),
          const SizedBox(height: 6),
          Text(
            '${plan.calories} kcal · ${plan.protein.round()}g protein · '
            '${plan.carbohydrates.round()}g carbs · ${plan.fats.round()}g fats',
            style: AppTextStyles.bodyMedium(),
          ),
          if (plan.meals.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...plan.meals.map(
              (meal) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(meal, style: AppTextStyles.bodyMedium()),
              ),
            ),
          ],
          if (plan.disclaimer.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              plan.disclaimer,
              style: const TextStyle(
                color: AppColors.textMutedDark,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
