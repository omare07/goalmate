import 'meal_log_item.dart';

class MealLog {
  final String id;
  final String userId;
  final String mealType; // breakfast, lunch, dinner, snack
  final DateTime loggedAt;
  final String? notes;
  
  // Aggregated totals (calculated from items)
  final double totalCalories;
  final double totalProtein;
  final double totalCarbohydrates;
  final double totalFat;
  
  // Original input for reference
  final String? originalInput;
  
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Relations
  final List<MealLogItem>? items;

  MealLog({
    required this.id,
    required this.userId,
    required this.mealType,
    required this.loggedAt,
    this.notes,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbohydrates,
    required this.totalFat,
    this.originalInput,
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: json['id'] as String,
      userId: json['userId'] as String,
      mealType: json['mealType'] as String,
      loggedAt: DateTime.parse(json['loggedAt'] as String),
      notes: json['notes'] as String?,
      totalCalories: (json['totalCalories'] as num).toDouble(),
      totalProtein: (json['totalProtein'] as num).toDouble(),
      totalCarbohydrates: (json['totalCarbohydrates'] as num).toDouble(),
      totalFat: (json['totalFat'] as num).toDouble(),
      originalInput: json['originalInput'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items: json['items'] != null
          ? (json['items'] as List).map((item) => MealLogItem.fromJson(item as Map<String, dynamic>)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'mealType': mealType,
      'loggedAt': loggedAt.toIso8601String(),
      'notes': notes,
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbohydrates': totalCarbohydrates,
      'totalFat': totalFat,
      'originalInput': originalInput,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'items': items?.map((item) => item.toJson()).toList(),
    };
  }

  String get mealTypeLabel {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return 'Breakfast';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Dinner';
      case 'snack':
        return 'Snack';
      default:
        return mealType;
    }
  }

  int get itemCount => items?.length ?? 0;
}
