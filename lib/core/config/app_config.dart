import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://api.fitpal.app/v1';

  static String get aiApiUrl =>
      dotenv.env['AI_API_URL'] ?? 'https://ai.fitpal.app/v1';

  static String get environment =>
      dotenv.env['APP_ENV'] ?? 'development';

  static bool get isDevelopment => environment == 'development';
}
