import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://api.fitpal.app/api/v1';

  static String get aiApiUrl {
    final configuredUrl = dotenv.env['AI_API_URL'];
    if (configuredUrl != null && configuredUrl.trim().isNotEmpty) {
      return configuredUrl.trim();
    }
    return '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/chat';
  }

  static String get environment => dotenv.env['APP_ENV'] ?? 'development';

  static bool get isDevelopment => environment == 'development';
}
