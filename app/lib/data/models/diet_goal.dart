class DietGoal {
  final String id;
  final String userId;
  final int dailyCalories;
  final int proteinGrams;
  final int carbohydratesGrams;
  final int fatGrams;
  final int? fiberGrams;
  final int? sodiumMg;
  final int? waterMl;
  final DateTime createdAt;
  final DateTime updatedAt;

  DietGoal({
    required this.id,
    required this.userId,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbohydratesGrams,
    required this.fatGrams,
    this.fiberGrams,
    this.sodiumMg,
    this.waterMl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DietGoal.fromJson(Map<String, dynamic> json) {
    return DietGoal(
      id: json['id'] as String,
      userId: json['userId'] as String,
      dailyCalories: json['dailyCalories'] as int,
      proteinGrams: json['proteinGrams'] as int,
      carbohydratesGrams: json['carbohydratesGrams'] as int,
      fatGrams: json['fatGrams'] as int,
      fiberGrams: json['fiberGrams'] as int?,
      sodiumMg: json['sodiumMg'] as int?,
      waterMl: json['waterMl'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'dailyCalories': dailyCalories,
      'proteinGrams': proteinGrams,
      'carbohydratesGrams': carbohydratesGrams,
      'fatGrams': fatGrams,
      'fiberGrams': fiberGrams,
      'sodiumMg': sodiumMg,
      'waterMl': waterMl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  DietGoal copyWith({
    String? id,
    String? userId,
    int? dailyCalories,
    int? proteinGrams,
    int? carbohydratesGrams,
    int? fatGrams,
    int? fiberGrams,
    int? sodiumMg,
    int? waterMl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DietGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbohydratesGrams: carbohydratesGrams ?? this.carbohydratesGrams,
      fatGrams: fatGrams ?? this.fatGrams,
      fiberGrams: fiberGrams ?? this.fiberGrams,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      waterMl: waterMl ?? this.waterMl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
