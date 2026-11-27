class ApiEndpoints {
  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String userProfile = '/auth/me';

  // Dashboard & User Metrics
  static const String userMetrics = '/user/metrics';

  // Nutrition Endpoints
  static const String nutritionSummary = '/nutrition/summary';
  static const String foodSearch = '/nutrition/foods/search';
  static const String logFood = '/nutrition/logs';

  // Workouts Endpoints
  static const String workoutPlans = '/workouts/plans';
  static const String exerciseCatalog = '/workouts/exercises';
  static const String logWorkout = '/workouts/logs';

  // Progress Endpoints
  static const String weightHistory = '/progress/weight';
  static const String workoutHistory = '/progress/workouts';
  static const String calorieHistory = '/progress/calories';

  // AI Coach Endpoints
  static const String aiChat = '/ai-coach/chat';
  static const String aiRecommendations = '/ai-coach/recommendations';
}
