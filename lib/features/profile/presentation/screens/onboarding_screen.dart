import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/user_profile.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final bool isEditing;

  const OnboardingScreen({super.key, this.isEditing = false});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = List.generate(3, (_) => GlobalKey<FormState>());
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _targetWeight = TextEditingController();
  final _pageController = PageController();
  int _page = 0;
  String? _gender;
  String _goal = 'weight_loss';
  String _experience = 'beginner';
  String _activity = 'moderate';
  final Set<String> _equipment = {};
  final Set<String> _workouts = {};
  final Set<String> _diet = {};
  bool _loading = false;
  bool _profileLoading = false;
  String? _error;

  static const _equipmentOptions = [
    'bodyweight',
    'dumbbells',
    'barbell',
    'resistance bands',
    'kettlebell',
    'gym machines',
  ];
  static const _workoutOptions = [
    'strength',
    'cardio',
    'mobility',
    'full body',
    'home workouts',
  ];
  static const _dietOptions = [
    'vegetarian',
    'vegan',
    'pescatarian',
    'gluten-free',
    'dairy-free',
    'halal',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _profileLoading = true;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ref.read(profileRepositoryProvider).getProfile();
      if (!mounted) return;
      setState(() {
        _age.text = profile.age?.toString() ?? '';
        _height.text = profile.heightCm?.toString() ?? '';
        _weight.text = profile.currentWeightKg?.toString() ?? '';
        _targetWeight.text = profile.targetWeightKg?.toString() ?? '';
        _gender = profile.gender;
        _goal = profile.fitnessGoal ?? _goal;
        _experience = profile.experienceLevel ?? _experience;
        _activity = profile.activityLevel ?? _activity;
        _equipment.addAll(profile.trainingEquipment ?? const []);
        _workouts.addAll(profile.workoutPreferences ?? const []);
        _diet.addAll(profile.dietaryPreferences ?? const []);
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'Your saved profile could not be loaded. Check your connection.';
        });
      }
    } finally {
      if (mounted) setState(() => _profileLoading = false);
    }
  }

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    _targetWeight.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (!(_pages[_page].currentState?.validate() ?? false)) return;
    if (_page < 2) {
      setState(() => _page++);
      _pageController.animateToPage(
        _page,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      _save();
    }
  }

  Future<void> _save() async {
    if (!_pages[2].currentState!.validate()) return;
    if (_equipment.isEmpty || _workouts.isEmpty) {
      setState(() {
        _error = 'Choose at least one equipment option and workout preference.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final name = ref.read(authControllerProvider).user?.name;
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            UserProfile(
              fullName: name,
              age: int.parse(_age.text.trim()),
              gender: _gender,
              heightCm: double.parse(_height.text.trim()),
              currentWeightKg: double.parse(_weight.text.trim()),
              targetWeightKg: double.tryParse(_targetWeight.text.trim()),
              fitnessGoal: _goal,
              experienceLevel: _experience,
              activityLevel: _activity,
              trainingEquipment: _equipment.toList()..sort(),
              workoutPreferences: _workouts.toList()..sort(),
              dietaryPreferences: _diet.toList()..sort(),
            ),
          );
      ref.read(authControllerProvider.notifier).markOnboardingComplete();
      ref.invalidate(userProfileProvider);
      ref.invalidate(currentUserProvider);
      ref.invalidate(waterIntakeProvider);
      if (!mounted) return;
      if (widget.isEditing) {
        context.pop();
      } else {
        context.go('/dashboard');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = _errorMessage(error);
          _loading = false;
        });
      }
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      switch (error.response?.statusCode) {
        case 422:
          return 'Some profile details were rejected. Check your answers and try again.';
        case 503:
          return 'Your profile was saved, but personalized AI context is temporarily unavailable. Try saving again shortly.';
        case 500:
          return 'FitPal could not save your profile because of a server error. Please try again later.';
      }
    }
    return 'Could not save your profile. Check your connection and try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit fitness profile' : 'Your fitness profile',
        ),
        automaticallyImplyLeading: widget.isEditing,
      ),
      body: SafeArea(
        child: _profileLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditing
                              ? 'Update your training details'
                              : 'A plan that starts with you',
                          style: AppTextStyles.displayMedium(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your answers are saved to your FitPal profile and used to tailor workouts and advice.',
                          style: AppTextStyles.bodyMedium(),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: List.generate(
                            3,
                            (index) => Expanded(
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: index == 2 ? 0 : 8,
                                ),
                                height: 4,
                                decoration: BoxDecoration(
                                  color: index <= _page
                                      ? AppColors.primary
                                      : AppColors.darkSurfaceVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildBodyPage(),
                        _buildTrainingPage(),
                        _buildDietPage(),
                      ],
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        if (_page > 0)
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () {
                                    setState(() {
                                      _page--;
                                      _error = null;
                                    });
                                    _pageController.animateToPage(
                                      _page,
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      curve: Curves.easeOut,
                                    );
                                  },
                            child: const Text('Back'),
                          ),
                        Expanded(
                          child: PrimaryButton(
                            text: _page == 2 ? 'Save profile' : 'Continue',
                            isLoading: _loading,
                            onPressed: _next,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!widget.isEditing)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextButton(
                        onPressed: _loading
                            ? null
                            : () => context.go('/dashboard'),
                        child: const Text('Do this later'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildBodyPage() => Form(
    key: _pages[0],
    child: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        Text('About you', style: AppTextStyles.titleLarge()),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _age,
          label: 'Age',
          hintText: 'Age in years',
          prefixIcon: Icons.cake_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            final age = int.tryParse(value ?? '');
            return age == null || age < 13 || age > 120
                ? 'Enter an age between 13 and 120'
                : null;
          },
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String?>(
          initialValue: _gender,
          decoration: const InputDecoration(labelText: 'Gender (optional)'),
          items: const [
            DropdownMenuItem(value: null, child: Text('Prefer not to say')),
            DropdownMenuItem(value: 'female', child: Text('Female')),
            DropdownMenuItem(value: 'male', child: Text('Male')),
            DropdownMenuItem(value: 'non_binary', child: Text('Non-binary')),
          ],
          onChanged: (value) => setState(() => _gender = value),
        ),
        const SizedBox(height: 14),
        _numberField(
          _height,
          'Height (cm)',
          'Height in centimetres',
          Icons.height,
          80,
          250,
        ),
        const SizedBox(height: 14),
        _numberField(
          _weight,
          'Current weight (kg)',
          'Current weight in kilograms',
          Icons.monitor_weight_outlined,
          20,
          500,
        ),
        const SizedBox(height: 14),
        _numberField(
          _targetWeight,
          'Target weight (kg, optional)',
          'Leave blank if you do not have a target',
          Icons.flag_outlined,
          20,
          500,
          optional: true,
        ),
        const SizedBox(height: 18),
        _dropdown(
          label: 'Main goal',
          value: _goal,
          values: const {
            'weight_loss': 'Lose weight',
            'muscle_gain': 'Build muscle',
            'maintenance': 'Maintain fitness',
          },
          onChanged: (value) => setState(() => _goal = value),
        ),
      ],
    ),
  );

  Widget _buildTrainingPage() => Form(
    key: _pages[1],
    child: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        Text('How you train', style: AppTextStyles.titleLarge()),
        const SizedBox(height: 16),
        _dropdown(
          label: 'Experience',
          value: _experience,
          values: const {
            'beginner': 'Beginner',
            'intermediate': 'Intermediate',
            'advanced': 'Advanced',
          },
          onChanged: (value) => setState(() => _experience = value),
        ),
        const SizedBox(height: 14),
        _dropdown(
          label: 'Activity level',
          value: _activity,
          values: const {
            'sedentary': 'Mostly sitting',
            'light': 'Lightly active',
            'moderate': 'Moderately active',
            'active': 'Very active',
            'very_active': 'Highly active',
          },
          onChanged: (value) => setState(() => _activity = value),
        ),
        const SizedBox(height: 20),
        _selectionGroup(
          title: 'Equipment you can use',
          options: _equipmentOptions,
          selected: _equipment,
        ),
        const SizedBox(height: 18),
        _selectionGroup(
          title: 'Workouts you enjoy',
          options: _workoutOptions,
          selected: _workouts,
        ),
      ],
    ),
  );

  Widget _buildDietPage() => Form(
    key: _pages[2],
    child: ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      children: [
        Text('Food preferences', style: AppTextStyles.titleLarge()),
        const SizedBox(height: 8),
        Text(
          'Choose any dietary preferences. You can leave this blank if you have none.',
          style: AppTextStyles.bodyMedium(),
        ),
        const SizedBox(height: 20),
        _selectionGroup(
          title: 'Dietary preferences',
          options: _dietOptions,
          selected: _diet,
        ),
      ],
    ),
  );

  Widget _numberField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
    double min,
    double max, {
    bool optional = false,
  }) {
    return CustomTextField(
      controller: controller,
      label: label,
      hintText: hint,
      prefixIcon: icon,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (optional && (value == null || value.trim().isEmpty)) return null;
        final number = double.tryParse(value ?? '');
        return number == null || number < min || number > max
            ? 'Enter a value between $min and $max'
            : null;
      },
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> values,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: values.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }

  Widget _selectionGroup({
    required String title,
    required List<String> options,
    required Set<String> selected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.labelMedium()),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: options.map((option) {
            return FilterChip(
              label: Text(option),
              selected: selected.contains(option),
              onSelected: (checked) {
                setState(() {
                  if (checked) {
                    selected.add(option);
                  } else {
                    selected.remove(option);
                  }
                  _error = null;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
