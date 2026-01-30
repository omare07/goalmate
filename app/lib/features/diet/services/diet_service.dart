import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../data/models/diet_goal.dart';
import '../../../data/models/food_item.dart';
import '../../../data/models/meal_log.dart';
import '../../../data/models/daily_nutrient_total.dart';

final dietServiceProvider = Provider<DietService>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));

  // Interceptor to add token
  final token = ref.watch(authProvider).token;
  if (token != null) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  return DietService(dio);
});

class DietService {
  final Dio _dio;

  DietService(this._dio);

  // ==================== Goals ====================

  Future<DietGoal?> getGoals(String userId) async {
    try {
      final response = await _dio.get('/goals', queryParameters: {'userId': userId});
      if (response.data['success'] == true && response.data['data'] != null) {
        return DietGoal.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load goals: $e');
    }
  }

  Future<DietGoal> updateGoals(Map<String, dynamic> goalsData) async {
    try {
      final response = await _dio.put('/goals', data: goalsData);
      return DietGoal.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to update goals: $e');
    }
  }

  Future<Map<String, dynamic>> calculateTDEE(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/goals/calculate-tdee', data: data);
      return response.data['data'];
    } catch (e) {
      throw Exception('Failed to calculate TDEE: $e');
    }
  }

  // ==================== Food Items ====================

  Future<List<FoodItem>> searchFoods(String query) async {
    try {
      final response = await _dio.get('/food/search', queryParameters: {'q': query});
      final List<dynamic> data = response.data['data'];
      return data.map((json) => FoodItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search foods: $e');
    }
  }

  Future<FoodItem> getFoodById(String foodId) async {
    try {
      final response = await _dio.get('/food/$foodId');
      return FoodItem.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to get food: $e');
    }
  }

  Future<FoodItem> createCustomFood(Map<String, dynamic> foodData) async {
    try {
      final response = await _dio.post('/food', data: foodData);
      return FoodItem.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to create food: $e');
    }
  }

  // ==================== Meals ====================

  Future<MealLog> logMeal(Map<String, dynamic> mealData) async {
    try {
      final response = await _dio.post('/meals', data: mealData);
      return MealLog.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to log meal: $e');
    }
  }

  Future<List<MealLog>> getMeals({
    required String userId,
    String? date,
  }) async {
    try {
      final queryParams = <String, dynamic>{'userId': userId};
      if (date != null) queryParams['date'] = date;

      final response = await _dio.get('/meals', queryParameters: queryParams);
      final List<dynamic> data = response.data['data'];
      return data.map((json) => MealLog.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load meals: $e');
    }
  }

  Future<DailyNutrientTotal?> getDailyTotals({
    required String userId,
    required String date,
  }) async {
    try {
      final response = await _dio.get(
        '/meals/daily-totals',
        queryParameters: {
          'userId': userId,
          'date': date,
        },
      );
      if (response.data['success'] == true && response.data['data'] != null) {
        return DailyNutrientTotal.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load daily totals: $e');
    }
  }
}
