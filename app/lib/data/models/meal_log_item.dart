import 'food_item.dart';

class MealLogItem {
  final String id;
  final String mealLogId;
  final String foodItemId;
  final FoodItem? foodItem; // Populated when included in query
  final double servings;
  
  // Calculated values for this serving
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  
  final DateTime createdAt;

  MealLogItem({
    required this.id,
    required this.mealLogId,
    required this.foodItemId,
    this.foodItem,
    required this.servings,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.createdAt,
  });

  factory MealLogItem.fromJson(Map<String, dynamic> json) {
    return MealLogItem(
      id: json['id'] as String,
      mealLogId: json['mealLogId'] as String,
      foodItemId: json['foodItemId'] as String,
      foodItem: json['foodItem'] != null 
          ? FoodItem.fromJson(json['foodItem'] as Map<String, dynamic>)
          : null,
      servings: (json['servings'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbohydrates: (json['carbohydrates'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mealLogId': mealLogId,
      'foodItemId': foodItemId,
      'foodItem': foodItem?.toJson(),
      'servings': servings,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
