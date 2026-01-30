/// App Constants
///
/// Application-wide constants and configuration values.

/// API configuration
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:3000/api/v1';
  static const Duration timeout = Duration(seconds: 30);
  static const int maxRetries = 3;
}

/// Storage keys
class StorageKeys {
  StorageKeys._();

  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userPreferences = 'user_preferences';
  static const String themeMode = 'theme_mode';
  static const String onboardingComplete = 'onboarding_complete';
}

/// Route names
class RouteNames {
  RouteNames._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String chat = '/chat';
  static const String notes = '/notes';
  static const String noteDetail = '/notes/:id';
  static const String tasks = '/tasks';
  static const String taskDetail = '/tasks/:id';
  static const String diet = '/diet';
  static const String mealDetail = '/diet/meal/:id';
  static const String foodHistory = '/diet/foods';
  static const String analytics = '/analytics';
  static const String settings = '/settings';
  static const String profile = '/settings/profile';
  static const String search = '/search';
}

/// Animation durations
class AnimationDurations {
  AnimationDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}

/// Meal types
enum MealType {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snack');

  final String displayName;
  const MealType(this.displayName);
}

/// Task priority
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  final String displayName;
  const TaskPriority(this.displayName);
}

/// Task status
enum TaskStatus {
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  final String displayName;
  const TaskStatus(this.displayName);
}
