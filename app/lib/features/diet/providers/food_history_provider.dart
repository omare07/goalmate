import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/models/food_item.dart';
import '../services/diet_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../config/app_config.dart';
import '../data/mock_diet_data.dart';

part 'food_history_provider.g.dart';

@riverpod
class FoodHistory extends _$FoodHistory {
  @override
  FutureOr<List<FoodItem>> build() async {
    // In development mode, show mock food items
    if (AppConfig.isDevelopmentMode) {
      return MockDietData.getMockFoodItems();
    }
    return [];
  }

  Future<List<FoodItem>> searchFoods(String query) async {
    try {
      final service = ref.read(dietServiceProvider);
      return await service.searchFoods(query);
    } catch (e) {
      // If in development mode and backend fails, return mock search results
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock food search data');
        }
        return MockDietData.searchMockFoods(query);
      }
      rethrow;
    }
  }

  Future<void> createCustomFood({
    required String name,
    String? brand,
    required double servingSize,
    required String servingUnit,
    required double calories,
    required double protein,
    required double carbohydrates,
    required double fat,
    double? fiber,
    double? sodium,
    String? sourceUrl,
  }) async {
    final userId = ref.read(authProvider).userId;
    if (userId == null) throw Exception('User not authenticated');

    final service = ref.read(dietServiceProvider);

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.createCustomFood({
        'userId': userId,
        'name': name,
        'brand': brand,
        'servingSize': servingSize,
        'servingUnit': servingUnit,
        'calories': calories,
        'protein': protein,
        'carbohydrates': carbohydrates,
        'fat': fat,
        if (fiber != null) 'fiber': fiber,
        if (sodium != null) 'sodium': sodium,
        if (sourceUrl != null) 'sourceUrl': sourceUrl,
      });
      return ref.refresh(foodHistoryProvider.future);
    });
  }
}
