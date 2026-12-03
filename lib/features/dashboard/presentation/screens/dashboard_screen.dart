import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../progress/data/repositories/progress_repository.dart';
import '../../../workouts/data/repositories/workout_repository.dart';
import '../widgets/calorie_macro_card.dart';
import '../widgets/greeting_header.dart';
import '../widgets/todays_workout_card.dart';
import '../widgets/water_intake_card.dart';
import '../widgets/weekly_activity_chart.dart';
import '../widgets/weight_goal_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _profilePromptScheduled = false;

  void _scheduleProfilePrompt() {
    if (_profilePromptScheduled) return;
    _profilePromptScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.person_add_alt_1_rounded,
            color: AppColors.primary,
            size: 34,
          ),
          title: const Text('Complete your fitness profile'),
          content: const Text(
            'Add your goals and preferences to get workouts and coaching tailored to you.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.push('/onboarding?edit=true');
              },
              child: const Text('Complete profile'),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final authState = ref.watch(authControllerProvider);
    if (authState.onboardingComplete == false) {
      _scheduleProfilePrompt();
    }
    final userAsync = ref.watch(currentUserProvider);
    final workoutAsync = ref.watch(todayWorkoutProvider);
    final weeklyActivityAsync = ref.watch(weeklyActivityProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(currentUserProvider);
            ref.invalidate(todayWorkoutProvider);
            ref.invalidate(weeklyActivityProvider);
          },
          color: AppColors.primary,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. User Header & Greeting
                userAsync.when(
                  data: (user) => GreetingHeader(
                    userName: user.name,
                    onProfileTap: () => context.push('/profile'),
                  ),
                  loading: () => const SizedBox(
                    height: 50,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (err, stack) => Text(
                    'Your dashboard could not be loaded.',
                    style: AppTextStyles.bodyMedium(),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Weight Goal Card
                userAsync.when(
                  data: (user) =>
                      user.currentWeightKg > 0 && user.targetWeightKg > 0
                      ? WeightGoalCard(
                          currentWeight: user.currentWeightKg,
                          targetWeight: user.targetWeightKg,
                        )
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),

                // 3. Calorie & Macro Breakdown
                userAsync.when(
                  data: (user) => CalorieMacroCard(
                    consumedCalories: user.consumedCalories,
                    targetCalories: user.dailyCalorieTarget,
                    consumedProtein: user.consumedProteinGrams,
                    targetProtein: user.proteinTargetGrams,
                    consumedCarbs: user.consumedCarbsGrams,
                    targetCarbs: user.carbsTargetGrams,
                    consumedFats: user.consumedFatsGrams,
                    targetFats: user.fatsTargetGrams,
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),

                // 4. Quick Action Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionButton(
                        context,
                        icon: Icons.restaurant_menu_rounded,
                        label: 'Log Food',
                        color: AppColors.primary,
                        onTap: () => context.go('/nutrition'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionButton(
                        context,
                        icon: Icons.fitness_center_rounded,
                        label: 'Workouts',
                        color: AppColors.secondary,
                        onTap: () => context.go('/workouts'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickActionButton(
                        context,
                        icon: Icons.auto_awesome_rounded,
                        label: 'AI Coach',
                        color: AppColors.accentPurple,
                        onTap: () => context.go('/ai-coach'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. Water Intake Progress
                userAsync.when(
                  data: (user) => WaterIntakeCard(
                    currentWaterLiters: user.waterIntakeLiters,
                    targetWaterLiters: user.waterTargetLiters,
                    onWaterAdded: (newVolume) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Updated water intake: ${newVolume.toStringAsFixed(2)}L',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 20),

                // 6. Today's Workout Card
                Text("Today's Plan", style: AppTextStyles.titleMedium()),
                const SizedBox(height: 12),
                workoutAsync.when(
                  data: (plan) => plan == null
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.darkBorder),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'No workout plan yet.',
                                style: TextStyle(
                                  color: AppColors.textSecondaryDark,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => context.go('/workouts'),
                                child: const Text('Explore workouts'),
                              ),
                            ],
                          ),
                        )
                      : TodaysWorkoutCard(
                          workoutPlan: plan,
                          onStartWorkout: () => context.go('/workouts'),
                        ),
                  loading: () => Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (err, stack) => Text('Error loading workout: $err'),
                ),
                const SizedBox(height: 20),

                // 7. Weekly Activity Summary
                weeklyActivityAsync.when(
                  data: (weeklySummary) =>
                      WeeklyActivityChart(weeklyData: weeklySummary),
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimaryDark,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
