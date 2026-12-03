import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/nutrition_repository.dart';

class GenerateNutritionScreen extends ConsumerStatefulWidget {
  const GenerateNutritionScreen({super.key});

  @override
  ConsumerState<GenerateNutritionScreen> createState() =>
      _GenerateNutritionScreenState();
}

class _GenerateNutritionScreenState
    extends ConsumerState<GenerateNutritionScreen> {
  static const _dietOptions = [
    'vegetarian',
    'vegan',
    'pescatarian',
    'gluten-free',
    'dairy-free',
    'halal',
  ];

  final _restrictionsController = TextEditingController();
  final Set<String> _dietaryPreferences = {};
  bool _isLoading = false;
  bool _profileLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final profile = await ref.read(profileRepositoryProvider).getProfile();
      if (mounted) {
        setState(() {
          _dietaryPreferences.addAll(profile.dietaryPreferences ?? const []);
          _profileLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _profileLoading = false;
          _error = 'Your dietary preferences could not be loaded.';
        });
      }
    }
  }

  @override
  void dispose() {
    _restrictionsController.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref
          .read(nutritionRepositoryProvider)
          .generateNutritionPlan(
            dietaryPreferences: _dietaryPreferences.toList(),
            foodRestrictions: _restrictionsController.text
                .split(',')
                .map((item) => item.trim())
                .where((item) => item.isNotEmpty)
                .toSet()
                .toList(),
          );
      ref.invalidate(nutritionPlansProvider);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error =
              'Nutrition plan generation failed. Complete your profile and try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generate AI meal plan')),
      body: SafeArea(
        child: _profileLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Nutrition for your goals',
                    style: AppTextStyles.titleLarge(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your age, measurements, activity and saved preferences are used by the plan generator.',
                    style: AppTextStyles.bodyMedium(),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Dietary preferences',
                    style: AppTextStyles.labelMedium(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _dietOptions.map((option) {
                      return FilterChip(
                        label: Text(option),
                        selected: _dietaryPreferences.contains(option),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _dietaryPreferences.add(option);
                            } else {
                              _dietaryPreferences.remove(option);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _restrictionsController,
                    decoration: const InputDecoration(
                      labelText: 'Foods to avoid',
                      hintText: 'Separate items with commas',
                      helperText: 'For allergies or foods you do not eat.',
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Generate meal plan',
                    isLoading: _isLoading,
                    icon: Icons.auto_awesome,
                    onPressed: _isLoading ? null : _generate,
                  ),
                ],
              ),
      ),
    );
  }
}
