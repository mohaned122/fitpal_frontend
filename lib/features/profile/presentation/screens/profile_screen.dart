import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/user_profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name ?? 'Your profile';
    final email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(userProfileProvider),
          child: profile.when(
            data: (data) => _profileContent(
              context,
              data,
              name: data.fullName?.trim().isNotEmpty == true
                  ? data.fullName!.trim()
                  : name,
              email: email,
            ),
            loading: () => ListView(
              children: [
                const SizedBox(
                  height: 360,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
            error: (error, stack) => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 100),
                const Icon(
                  Icons.person_off_outlined,
                  color: AppColors.textMutedDark,
                  size: 44,
                ),
                const SizedBox(height: 16),
                Text(
                  'Profile unavailable',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check your connection and try loading your profile again.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium(),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(userProfileProvider),
                    child: const Text('Try again'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileContent(
    BuildContext context,
    UserProfile profile, {
    required String name,
    required String email,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.titleLarge()),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(email, style: AppTextStyles.bodyMedium()),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!profile.onboardingComplete)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your fitness profile',
                  style: AppTextStyles.titleMedium(),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add your goals and preferences to personalize workouts and coaching.',
                  style: AppTextStyles.bodyMedium(),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/onboarding?edit=true'),
                  child: const Text('Complete profile'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Text('Fitness details', style: AppTextStyles.titleMedium()),
        const SizedBox(height: 10),
        _detailList([
          _ProfileDetail(
            'Age',
            profile.age == null ? null : '${profile.age} years',
          ),
          _ProfileDetail('Gender', _readable(profile.gender)),
          _ProfileDetail(
            'Height',
            profile.heightCm == null
                ? null
                : '${profile.heightCm!.toStringAsFixed(0)} cm',
          ),
          _ProfileDetail(
            'Current weight',
            profile.currentWeightKg == null
                ? null
                : '${profile.currentWeightKg!.toStringAsFixed(1)} kg',
          ),
          _ProfileDetail(
            'Target weight',
            profile.targetWeightKg == null
                ? null
                : '${profile.targetWeightKg!.toStringAsFixed(1)} kg',
          ),
          _ProfileDetail('Goal', _readable(profile.fitnessGoal)),
          _ProfileDetail('Experience', _readable(profile.experienceLevel)),
          _ProfileDetail('Activity level', _readable(profile.activityLevel)),
        ]),
        const SizedBox(height: 18),
        _preferenceSection('Training equipment', profile.trainingEquipment),
        _preferenceSection('Workout preferences', profile.workoutPreferences),
        _preferenceSection('Dietary preferences', profile.dietaryPreferences),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => context.push('/onboarding?edit=true'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit fitness profile'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Settings'),
        ),
      ],
    );
  }

  Widget _detailList(List<_ProfileDetail> details) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        children: details.map((detail) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(detail.label, style: AppTextStyles.bodyMedium()),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    detail.value ?? 'Not set',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: detail.value == null
                          ? AppColors.textMutedDark
                          : AppColors.textPrimaryDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _preferenceSection(String title, List<String>? values) {
    final selected = values ?? const <String>[];
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleMedium()),
          const SizedBox(height: 8),
          if (selected.isEmpty)
            Text('No preferences saved', style: AppTextStyles.bodyMedium())
          else
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: selected
                  .map((value) => Chip(label: Text(_readable(value) ?? value)))
                  .toList(),
            ),
        ],
      ),
    );
  }

  String? _readable(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value
        .split(RegExp(r'[_\s]+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

class _ProfileDetail {
  final String label;
  final String? value;

  const _ProfileDetail(this.label, this.value);
}
