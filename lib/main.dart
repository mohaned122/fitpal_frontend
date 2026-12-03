import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/router.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/storage/local_storage_service.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.init();

  final preferences = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(
    preferences,
    const FlutterSecureStorage(),
  );
  final container = ProviderContainer(
    overrides: [localStorageServiceProvider.overrideWithValue(localStorage)],
  );

  await container.read(authControllerProvider.notifier).restoreSession();
  final authState = container.read(authControllerProvider);
  if (authState.isAuthenticated) {
    appRouter.go('/dashboard');
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const FitPalApp()),
  );
}
