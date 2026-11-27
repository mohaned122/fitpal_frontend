import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/repositories/nutrition_repository.dart';
import '../../domain/models/food_item.dart';

class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key});

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();
  final _servingController = TextEditingController(text: '1 portion (200g)');

  MealType _selectedMeal = MealType.lunch;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    _servingController.dispose();
    super.dispose();
  }

  Future<void> _submitFood() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final newFood = FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        calories: int.parse(_caloriesController.text.trim()),
        proteinGrams: double.parse(_proteinController.text.trim()),
        carbsGrams: double.parse(_carbsController.text.trim()),
        fatsGrams: double.parse(_fatsController.text.trim()),
        servingSize: _servingController.text.trim(),
        mealType: _selectedMeal,
        imageUrl:
            'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=400&auto=format&fit=crop',
      );

      final repo = ref.read(nutritionRepositoryProvider);
      await repo.addFoodItem(newFood);
      ref.invalidate(todayFoodsProvider);

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${newFood.name} added to ${_selectedMeal.name}!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Food'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Log Your Meal 🥑', style: AppTextStyles.titleLarge()),
                const SizedBox(height: 6),
                Text('Enter nutrition details to keep your macros on target', style: AppTextStyles.bodyMedium()),
                const SizedBox(height: 20),

                CustomTextField(
                  controller: _nameController,
                  label: 'Food Name',
                  hintText: 'e.g. Salmon Fillet',
                  prefixIcon: Icons.fastfood_outlined,
                  validator: (v) => v == null || v.isEmpty ? 'Enter food name' : null,
                ),
                const SizedBox(height: 16),

                Text('Meal Category', style: AppTextStyles.labelMedium()),
                const SizedBox(height: 8),
                Row(
                  children: MealType.values.map((type) {
                    final isSelected = _selectedMeal == type;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedMeal = type),
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.darkBorder,
                            ),
                          ),
                          child: Text(
                            type.name.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textSecondaryDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _caloriesController,
                        label: 'Calories (kcal)',
                        hintText: '350',
                        prefixIcon: Icons.local_fire_department_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: _servingController,
                        label: 'Serving Size',
                        hintText: '100g',
                        prefixIcon: Icons.scale_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _proteinController,
                        label: 'Protein (g)',
                        hintText: '25',
                        prefixIcon: Icons.fitness_center_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomTextField(
                        controller: _carbsController,
                        label: 'Carbs (g)',
                        hintText: '30',
                        prefixIcon: Icons.grain_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomTextField(
                        controller: _fatsController,
                        label: 'Fats (g)',
                        hintText: '10',
                        prefixIcon: Icons.opacity_outlined,
                        keyboardType: TextInputType.number,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                PrimaryButton(
                  text: 'Save Food Item',
                  isLoading: _isLoading,
                  onPressed: _submitFood,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
