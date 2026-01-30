import 'package:dio/dio.dart';
import '../models/diet_goal.dart';
import '../models/food_item.dart';
import '../models/meal_log.dart';
import '../models/daily_nutrient_total.dart';

class DietRepository {
  final Dio _dio;
  final String baseUrl;

  DietRepository({
    required Dio dio,
    required this.baseUrl,
  }) : _dio = dio;

  // ==================== Goals ====================

  /// Get user's diet goals
  Future<DietGoal?> getGoals(String userId) async {
    try {
      final response = await _dio.get(
        '$baseUrl/goals',
        queryParameters: {'userId': userId},
      );

      if (response.data['success'] == true && response.data['data'] != null) {
        return DietGoal.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching goals: $e');
    }
  }

  /// Update user's diet goals
  Future<DietGoal> updateGoals({
    required String userId,
    required int dailyCalories,
    required int proteinGrams,
    required int carbohydratesGrams,
    required int fatGrams,
    int? fiberGrams,
    int? sodiumMg,
    int? waterMl,
  }) async {
    try {
      final response = await _dio.put(
        '$baseUrl/goals',
        data: {
          'userId': userId,
          'dailyCalories': dailyCalories,
          'proteinGrams': proteinGrams,
          'carbohydratesGrams': carbohydratesGrams,
          'fatGrams': fatGrams,
          if (fiberGrams != null) 'fiberGrams': fiberGrams,
          if (sodiumMg != null) 'sodiumMg': sodiumMg,
          if (waterMl != null) 'waterMl': waterMl,
        },
      );

      if (response.data['success'] == true) {
        return DietGoal.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to update goals');
      }
    } catch (e) {
      throw Exception('Error updating goals: $e');
    }
  }

  /// Calculate TDEE
  Future<Map<String, dynamic>> calculateTDEE({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String activityLevel,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/goals/calculate-tdee',
        data: {
          'weightKg': weightKg,
          'heightCm': heightCm,
          'age': age,
          'gender': gender,
          'activityLevel': activityLevel,
        },
      );

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception('Failed to calculate TDEE');
      }
    } catch (e) {
      throw Exception('Error calculating TDEE: $e');
    }
  }

  // ==================== Food Items ====================

  /// Search for foods
  Future<List<FoodItem>> searchFoods(String query) async {
    try {
      final response = await _dio.get(
        '$baseUrl/food/search',
        queryParameters: {'q': query},
      );

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => FoodItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search foods');
      }
    } catch (e) {
      throw Exception('Error searching foods: $e');
    }
  }

  /// Get food by ID
  Future<FoodItem> getFoodById(String foodId) async {
    try {
      final response = await _dio.get('$baseUrl/food/$foodId');

      if (response.data['success'] == true) {
        return FoodItem.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to get food');
      }
    } catch (e) {
      throw Exception('Error getting food: $e');
    }
  }

  /// Create custom food
  Future<FoodItem> createCustomFood({
    required String userId,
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
    try {
      final response = await _dio.post(
        '$baseUrl/food',
        data: {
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
        },
      );

      if (response.data['success'] == true) {
        return FoodItem.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to create food');
      }
    } catch (e) {
      throw Exception('Error creating food: $e');
    }
  }

  // ==================== Meals ====================

  /// Log a meal
  Future<MealLog> logMeal({
    required String userId,
    required String mealType,
    DateTime? loggedAt,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/meals',
        data: {
          'userId': userId,
          'mealType': mealType,
          'loggedAt': loggedAt?.toIso8601String(),
          'notes': notes,
          'items': items,
        },
      );

      if (response.data['success'] == true) {
        return MealLog.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to log meal');
      }
    } catch (e) {
      throw Exception('Error logging meal: $e');
    }
  }

  /// Get meals for a specific date
  Future<List<MealLog>> getMeals({
    required String userId,
    String? date, // YYYY-MM-DD format
  }) async {
    try {
      final queryParams = <String, dynamic>{'userId': userId};
      if (date != null) queryParams['date'] = date;

      final response = await _dio.get(
        '$baseUrl/meals',
        queryParameters: queryParams,
      );

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => MealLog.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get meals');
      }
    } catch (e) {
      throw Exception('Error getting meals: $e');
    }
  }

  /// Get daily nutrient totals
  Future<DailyNutrientTotal?> getDailyTotals({
    required String userId,
    required String date, // YYYY-MM-DD format
  }) async {
    try {
      final response = await _dio.get(
        '$baseUrl/meals/daily-totals',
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
      throw Exception('Error getting daily totals: $e');
    }
  }
}
