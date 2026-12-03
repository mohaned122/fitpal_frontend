import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/workout_repository.dart';
import 'workout_session_screen.dart';

class GenerateWorkoutScreen extends ConsumerStatefulWidget {
  const GenerateWorkoutScreen({super.key});

  @override
  ConsumerState<GenerateWorkoutScreen> createState() =>
      _GenerateWorkoutScreenState();
}

class _GenerateWorkoutScreenState extends ConsumerState<GenerateWorkoutScreen> {
  static const _equipmentOptions = [
    'bodyweight',
    'dumbbells',
    'barbell',
    'resistance bands',
    'kettlebell',
    'gym machines',
  ];

  final _focusController = TextEditingController();
  final Set<String> _selectedEquipment = {};
  int _durationMinutes = 45;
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
      if (!mounted) return;
      setState(() {
        _selectedEquipment.addAll(profile.trainingEquipment ?? const []);
        _focusController.text = profile.workoutPreferences?.join(', ') ?? '';
        _profileLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _profileLoading = false;
          _error = 'Your fitness profile could not be loaded.';
        });
      }
    }
  }

  @override
  void dispose() {
    _focusController.dispose();
    super.dispose();
  }

  Future<void> _generateWorkout() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final plan = await ref
          .read(workoutRepositoryProvider)
          .generateWorkoutPlan(
            focus: _focusController.text.trim().isEmpty
                ? null
                : _focusController.text.trim(),
            availableEquipment: _selectedEquipment.toList(),
            durationMinutes: _durationMinutes,
          );
      ref.invalidate(allWorkoutsProvider);
      ref.invalidate(todayWorkoutProvider);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => WorkoutSessionScreen(workoutPlan: plan),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error =
              'Workout generation failed. Complete your profile and try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generate AI Workout')),
      body: SafeArea(
        child: _profileLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'A plan built around you',
                    style: AppTextStyles.titleLarge(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your saved goal and experience level are included automatically.',
                    style: AppTextStyles.bodyMedium(),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _focusController,
                    decoration: const InputDecoration(
                      labelText: 'Workout focus (optional)',
                      hintText: 'For example, strength and mobility',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Equipment for this session',
                    style: AppTextStyles.labelMedium(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _equipmentOptions.map((item) {
                      return FilterChip(
                        label: Text(item),
                        selected: _selectedEquipment.contains(item),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedEquipment.add(item);
                            } else {
                              _selectedEquipment.remove(item);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Duration: $_durationMinutes minutes',
                    style: AppTextStyles.labelMedium(),
                  ),
                  Slider(
                    value: _durationMinutes.toDouble(),
                    min: 15,
                    max: 120,
                    divisions: 7,
                    activeColor: AppColors.primary,
                    onChanged: (value) =>
                        setState(() => _durationMinutes = value.round()),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                    text: 'Generate workout',
                    isLoading: _isLoading,
                    icon: Icons.auto_awesome,
                    onPressed: _isLoading ? null : _generateWorkout,
                  ),
                ],
              ),
      ),
    );
  }
}
