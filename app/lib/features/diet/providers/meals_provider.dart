import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/models/meal_log.dart';
import '../services/diet_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../config/app_config.dart';
import '../data/mock_diet_data.dart';

part 'meals_provider.g.dart';

@riverpod
class Meals extends _$Meals {
  String? _currentDate;

  @override
  FutureOr<List<MealLog>> build({String? date}) async {
    _currentDate = date ?? _formatDate(DateTime.now());
    final userId = ref.watch(authProvider).userId;
    if (userId == null) return [];

    // Try to fetch from backend
    try {
      return await ref.watch(dietServiceProvider).getMeals(
        userId: userId,
        date: _currentDate,
      );
    } catch (e) {
      // If in development mode and backend fails, return mock data
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock meals data');
        }
        return MockDietData.getMockMeals();
      }
      rethrow;
    }
  }

  Future<void> logMeal({
    required String mealType,
    DateTime? loggedAt,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    final userId = ref.read(authProvider).userId;
    if (userId == null) throw Exception('User not authenticated');

    final service = ref.read(dietServiceProvider);

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.logMeal({
        'userId': userId,
        'mealType': mealType,
        'loggedAt': loggedAt?.toIso8601String(),
        'notes': notes,
        'items': items,
      });
      return ref.refresh(mealsProvider(date: _currentDate).future);
    });
  }

  Future<void> refreshMeals({String? date}) async {
    _currentDate = date ?? _currentDate;
    ref.invalidateSelf();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
