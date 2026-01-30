import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/models/diet_goal.dart';
import '../services/diet_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../config/app_config.dart';
import '../data/mock_diet_data.dart';

part 'diet_goals_provider.g.dart';

@riverpod
class DietGoals extends _$DietGoals {
  @override
  FutureOr<DietGoal?> build() async {
    final userId = ref.watch(authProvider).userId;
    if (userId == null) return null;
    
    // Try to fetch from backend
    try {
      return await ref.watch(dietServiceProvider).getGoals(userId);
    } catch (e) {
      // If in development mode and backend fails, return mock data
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock diet goals data');
        }
        return MockDietData.getMockGoals();
      }
      rethrow;
    }
  }

  Future<void> updateGoals({
    required int dailyCalories,
    required int proteinGrams,
    required int carbohydratesGrams,
    required int fatGrams,
    int? fiberGrams,
    int? sodiumMg,
    int? waterMl,
  }) async {
    final userId = ref.read(authProvider).userId;
    if (userId == null) throw Exception('User not authenticated');

    final service = ref.read(dietServiceProvider);

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.updateGoals({
        'userId': userId,
        'dailyCalories': dailyCalories,
        'proteinGrams': proteinGrams,
        'carbohydratesGrams': carbohydratesGrams,
        'fatGrams': fatGrams,
        if (fiberGrams != null) 'fiberGrams': fiberGrams,
        if (sodiumMg != null) 'sodiumMg': sodiumMg,
        if (waterMl != null) 'waterMl': waterMl,
      });
      return ref.refresh(dietGoalsProvider.future);
    });
  }

  Future<Map<String, dynamic>> calculateTDEE({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String activityLevel,
  }) async {
    final service = ref.read(dietServiceProvider);
    return await service.calculateTDEE({
      'weightKg': weightKg,
      'heightCm': heightCm,
      'age': age,
      'gender': gender,
      'activityLevel': activityLevel,
    });
  }
}
