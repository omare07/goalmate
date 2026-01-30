class FoodItem {
  final String id;
  final String? userId;
  final String name;
  final String? brand;
  final String? barcode;
  
  // Serving information
  final double servingSize;
  final String servingUnit;
  
  // Macronutrients (per serving)
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final double? fiber;
  final double? sugar;
  
  // Micronutrients (per serving)
  final double? sodium;
  final double? potassium;
  final double? cholesterol;
  final double? saturatedFat;
  final double? transFat;
  
  // Data source
  final String source; // manual, openfoodfacts, usda, web_search
  final String? sourceId;
  final String? sourceUrl;
  
  // Usage tracking
  final int useCount;
  final DateTime? lastUsedAt;
  
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;

  FoodItem({
    required this.id,
    this.userId,
    required this.name,
    this.brand,
    this.barcode,
    required this.servingSize,
    required this.servingUnit,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.fiber,
    this.sugar,
    this.sodium,
    this.potassium,
    this.cholesterol,
    this.saturatedFat,
    this.transFat,
    required this.source,
    this.sourceId,
    this.sourceUrl,
    required this.useCount,
    this.lastUsedAt,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      barcode: json['barcode'] as String?,
      servingSize: (json['servingSize'] as num).toDouble(),
      servingUnit: json['servingUnit'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbohydrates: (json['carbohydrates'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      fiber: json['fiber'] != null ? (json['fiber'] as num).toDouble() : null,
      sugar: json['sugar'] != null ? (json['sugar'] as num).toDouble() : null,
      sodium: json['sodium'] != null ? (json['sodium'] as num).toDouble() : null,
      potassium: json['potassium'] != null ? (json['potassium'] as num).toDouble() : null,
      cholesterol: json['cholesterol'] != null ? (json['cholesterol'] as num).toDouble() : null,
      saturatedFat: json['saturatedFat'] != null ? (json['saturatedFat'] as num).toDouble() : null,
      transFat: json['transFat'] != null ? (json['transFat'] as num).toDouble() : null,
      source: json['source'] as String,
      sourceId: json['sourceId'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      useCount: json['useCount'] as int,
      lastUsedAt: json['lastUsedAt'] != null ? DateTime.parse(json['lastUsedAt'] as String) : null,
      isVerified: json['isVerified'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'brand': brand,
      'barcode': barcode,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'potassium': potassium,
      'cholesterol': cholesterol,
      'saturatedFat': saturatedFat,
      'transFat': transFat,
      'source': source,
      'sourceId': sourceId,
      'sourceUrl': sourceUrl,
      'useCount': useCount,
      'lastUsedAt': lastUsedAt?.toIso8601String(),
      'isVerified': isVerified,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get displayName => brand != null ? '$brand $name' : name;
  
  String get sourceLabel {
    switch (source) {
      case 'manual':
        return 'Manual Entry';
      case 'openfoodfacts':
        return 'OpenFoodFacts';
      case 'usda':
        return 'USDA';
      case 'web_search':
        return 'Web Search';
      default:
        return 'Unknown';
    }
  }
}
