class DailyNutrientTotal {
  final String id;
  final String userId;
  final String date; // YYYY-MM-DD format
  
  final double totalCalories;
  final double totalProtein;
  final double totalCarbohydrates;
  final double totalFat;
  
  // Micronutrients
  final double totalFiber;
  final double totalSodium;
  final double totalPotassium;
  final double totalSugar;
  final double totalSaturatedFat;
  final double totalTransFat;
  final double totalCholesterol;
  
  final double waterIntakeMixed; // Water from food
  final double waterIntakeDirect; // Water logged directly
  
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyNutrientTotal({
    required this.id,
    required this.userId,
    required this.date,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbohydrates,
    required this.totalFat,
    required this.totalFiber,
    required this.totalSodium,
    required this.totalPotassium,
    required this.totalSugar,
    required this.totalSaturatedFat,
    required this.totalTransFat,
    required this.totalCholesterol,
    required this.waterIntakeMixed,
    required this.waterIntakeDirect,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyNutrientTotal.fromJson(Map<String, dynamic> json) {
    return DailyNutrientTotal(
      id: json['id'] as String,
      userId: json['userId'] as String,
      date: json['date'] as String,
      totalCalories: (json['totalCalories'] as num).toDouble(),
      totalProtein: (json['totalProtein'] as num).toDouble(),
      totalCarbohydrates: (json['totalCarbohydrates'] as num).toDouble(),
      totalFat: (json['totalFat'] as num).toDouble(),
      totalFiber: (json['totalFiber'] as num).toDouble(),
      totalSodium: (json['totalSodium'] as num).toDouble(),
      totalPotassium: (json['totalPotassium'] as num).toDouble(),
      totalSugar: (json['totalSugar'] as num).toDouble(),
      totalSaturatedFat: (json['totalSaturatedFat'] as num).toDouble(),
      totalTransFat: (json['totalTransFat'] as num).toDouble(),
      totalCholesterol: (json['totalCholesterol'] as num).toDouble(),
      waterIntakeMixed: (json['waterIntakeMixed'] as num).toDouble(),
      waterIntakeDirect: (json['waterIntakeDirect'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date,
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbohydrates': totalCarbohydrates,
      'totalFat': totalFat,
      'totalFiber': totalFiber,
      'totalSodium': totalSodium,
      'totalPotassium': totalPotassium,
      'totalSugar': totalSugar,
      'totalSaturatedFat': totalSaturatedFat,
      'totalTransFat': totalTransFat,
      'totalCholesterol': totalCholesterol,
      'waterIntakeMixed': waterIntakeMixed,
      'waterIntakeDirect': waterIntakeDirect,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  double get totalWater => waterIntakeMixed + waterIntakeDirect;
}
