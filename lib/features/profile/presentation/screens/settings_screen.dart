import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/profile_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You can sign back in to access your saved FitPal data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (shouldSignOut != true || !context.mounted) return;

    try {
      await ref.read(authControllerProvider.notifier).logout();
      ref.invalidate(userProfileProvider);
      ref.invalidate(currentUserProvider);
      if (context.mounted) context.go('/welcome');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not securely clear this session. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text('Account', style: AppTextStyles.titleMedium()),
            const SizedBox(height: 10),
            Container(
              decoration: _decoration(),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: AppColors.primary,
                    ),
                    title: Text(user?.name ?? 'FitPal account'),
                    subtitle: Text(user?.email ?? 'Signed-in account'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.manage_accounts_outlined,
                      color: AppColors.textSecondaryDark,
                    ),
                    title: const Text('Fitness profile'),
                    subtitle: const Text('Goals, measurements and preferences'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Session', style: AppTextStyles.titleMedium()),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: _decoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your account data stays saved when you sign out.',
                    style: AppTextStyles.bodyMedium(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmSignOut(context, ref),
                      icon: const Icon(Icons.logout, color: AppColors.error),
                      label: const Text(
                        'Sign out',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _decoration() => BoxDecoration(
    color: AppColors.darkSurface,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.darkBorder),
  );
}
