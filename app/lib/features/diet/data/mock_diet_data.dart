import '../../../data/models/diet_goal.dart';
import '../../../data/models/food_item.dart';
import '../../../data/models/meal_log.dart';
import '../../../data/models/meal_log_item.dart';
import '../../../data/models/daily_nutrient_total.dart';

/// Mock data for development and offline testing
class MockDietData {
  static DietGoal getMockGoals() {
    return DietGoal(
      id: 'mock-goal-1',
      userId: 'mock-user',
      dailyCalories: 2000,
      proteinGrams: 150,
      carbohydratesGrams: 200,
      fatGrams: 67,
      fiberGrams: 30,
      sodiumMg: 2300,
      waterMl: 2000,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );
  }

  static List<FoodItem> getMockFoodItems() {
    return [
      FoodItem(
        id: 'food-1',
        name: 'Chicken Breast',
        brand: 'Generic',
        servingSize: 100,
        servingUnit: 'g',
        calories: 165,
        protein: 31,
        carbohydrates: 0,
        fat: 3.6,
        fiber: 0,
        sodium: 74,
        source: 'usda',
        useCount: 15,
        lastUsedAt: DateTime.now().subtract(const Duration(days: 1)),
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
      FoodItem(
        id: 'food-2',
        name: 'Brown Rice',
        servingSize: 100,
        servingUnit: 'g',
        calories: 112,
        protein: 2.6,
        carbohydrates: 24,
        fat: 0.9,
        fiber: 1.8,
        sodium: 5,
        source: 'usda',
        useCount: 20,
        lastUsedAt: DateTime.now().subtract(const Duration(days: 2)),
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
      FoodItem(
        id: 'food-3',
        name: 'Avocado',
        servingSize: 100,
        servingUnit: 'g',
        calories: 160,
        protein: 2,
        carbohydrates: 8.5,
        fat: 14.7,
        fiber: 6.7,
        sodium: 7,
        source: 'usda',
        useCount: 8,
        lastUsedAt: DateTime.now().subtract(const Duration(days: 3)),
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        updatedAt: DateTime.now().subtract(const Duration(days: 45)),
      ),
      FoodItem(
        id: 'food-4',
        name: 'Greek Yogurt',
        brand: 'Fage',
        servingSize: 150,
        servingUnit: 'g',
        calories: 97,
        protein: 10,
        carbohydrates: 3.6,
        fat: 5,
        fiber: 0,
        sodium: 36,
        source: 'openfoodfacts',
        useCount: 12,
        lastUsedAt: DateTime.now(),
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      FoodItem(
        id: 'food-5',
        name: 'Banana',
        servingSize: 118,
        servingUnit: 'g',
        calories: 105,
        protein: 1.3,
        carbohydrates: 27,
        fat: 0.4,
        fiber: 3.1,
        sodium: 1,
        source: 'usda',
        useCount: 25,
        lastUsedAt: DateTime.now(),
        isVerified: true,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now().subtract(const Duration(days: 90)),
      ),
    ];
  }

  static List<MealLog> getMockMeals() {
    final foodItems = getMockFoodItems();
    
    return [
      MealLog(
        id: 'meal-1',
        userId: 'mock-user',
        mealType: 'breakfast',
        loggedAt: DateTime.now().subtract(const Duration(hours: 4)),
        totalCalories: 450,
        totalProtein: 25,
        totalCarbohydrates: 45,
        totalFat: 15,
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 4)),
        items: [
          MealLogItem(
            id: 'item-1',
            mealLogId: 'meal-1',
            foodItemId: 'food-4',
            foodItem: foodItems[3], // Greek Yogurt
            servings: 2,
            calories: 194,
            protein: 20,
            carbohydrates: 7.2,
            fat: 10,
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          MealLogItem(
            id: 'item-2',
            mealLogId: 'meal-1',
            foodItemId: 'food-5',
            foodItem: foodItems[4], // Banana
            servings: 1,
            calories: 105,
            protein: 1.3,
            carbohydrates: 27,
            fat: 0.4,
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          MealLogItem(
            id: 'item-3',
            mealLogId: 'meal-1',
            foodItemId: 'food-3',
            foodItem: foodItems[2], // Avocado
            servings: 0.5,
            calories: 80,
            protein: 1,
            carbohydrates: 4.25,
            fat: 7.35,
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          ),
        ],
      ),
      MealLog(
        id: 'meal-2',
        userId: 'mock-user',
        mealType: 'lunch',
        loggedAt: DateTime.now().subtract(const Duration(hours: 1)),
        totalCalories: 520,
        totalProtein: 48,
        totalCarbohydrates: 36,
        totalFat: 12,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
        items: [
          MealLogItem(
            id: 'item-4',
            mealLogId: 'meal-2',
            foodItemId: 'food-1',
            foodItem: foodItems[0], // Chicken Breast
            servings: 1.5,
            calories: 247.5,
            protein: 46.5,
            carbohydrates: 0,
            fat: 5.4,
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
          MealLogItem(
            id: 'item-5',
            mealLogId: 'meal-2',
            foodItemId: 'food-2',
            foodItem: foodItems[1], // Brown Rice
            servings: 1.5,
            calories: 168,
            protein: 3.9,
            carbohydrates: 36,
            fat: 1.35,
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
      ),
    ];
  }

  static DailyNutrientTotal getMockDailyTotals() {
    return DailyNutrientTotal(
      id: 'daily-1',
      userId: 'mock-user',
      date: _formatDate(DateTime.now()),
      totalCalories: 970,
      totalProtein: 73,
      totalCarbohydrates: 81,
      totalFat: 27,
      totalFiber: 10,
      totalSodium: 150,
      totalPotassium: 2500,
      totalSugar: 45,
      totalSaturatedFat: 12,
      totalTransFat: 0,
      totalCholesterol: 15,
      waterIntakeMixed: 500,
      waterIntakeDirect: 1000,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Mock search results based on query
  static List<FoodItem> searchMockFoods(String query) {
    final allFoods = getMockFoodItems();
    if (query.isEmpty) return allFoods;
    
    final lowerQuery = query.toLowerCase();
    return allFoods.where((food) {
      return food.name.toLowerCase().contains(lowerQuery) ||
             (food.brand?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Mock analytics data
  static Map<String, dynamic> getMockAnalytics() {
    return {
      'avgCalories': 2150.0,
      'daysLogged': 6,
      'totalDays': 7,
      'currentStreak': 6,
      'weeklyCalories': [2100.0, 2300.0, 1950.0, 2200.0, 2150.0, 2400.0, 2050.0],
      'macroDistribution': {
        'protein': 30.0,
        'carbs': 40.0,
        'fat': 30.0,
      },
    };
  }
}
