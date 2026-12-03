class ApiEndpoints {
  // System Endpoints
  static const String root = '/';
  static const String health = '/health';
  static const String apiVersion = '/api/v1/';

  // Auth Endpoints
  static const String signup = 'auth/signup';
  static const String login = 'auth/login';
  static const String refresh = 'auth/refresh';
  static const String recover = 'auth/recover';
  static const String authMe = 'auth/me';

  // Profile Endpoints
  static const String profileMe = 'profile/me';
  static const String profileProgress = 'profile/me/progress';
  static const String weightHistory = 'profile/me/weight-history';
  static const String water = 'profile/me/water';

  // Workouts Endpoints
  static const String workouts = 'workouts';
  static const String workoutsGenerate = 'workouts/generate';
  static String workoutDetail(String workoutId) => 'workouts/$workoutId';
  static String workoutComplete(String workoutId) => 'workouts/$workoutId/complete';

  // Nutrition Endpoints
  static const String nutrition = 'nutrition';
  static const String nutritionGenerate = 'nutrition/generate';
  static const String nutritionLogs = 'nutrition/logs';

  // Admin Documents Endpoint
  static const String adminDocuments = 'admin/documents';

  // Fitness Chat Endpoint
  static const String chat = 'chat';
}
