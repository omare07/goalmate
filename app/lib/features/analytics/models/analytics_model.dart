import 'package:freezed_annotation/freezed_annotation.dart';

part 'analytics_model.freezed.dart';
part 'analytics_model.g.dart';

@freezed
class TaskAggregation with _$TaskAggregation {
  const factory TaskAggregation({
    required String date,
    @Default(0) int tasksCreated,
    @Default(0) int tasksCompleted,
    @Default(0.0) double completionRate,
    @Default([]) List<int> productiveHours,
  }) = _TaskAggregation;

  factory TaskAggregation.fromJson(Map<String, dynamic> json) => _$TaskAggregationFromJson(json);
}

@freezed
class NoteAggregation with _$NoteAggregation {
  const factory NoteAggregation({
    required String date,
    @Default(0) int notesCreated,
    @Default(0) int totalWordCount,
    @Default([]) List<String> tagsUsed,
    @Default([]) List<String> categoriesUsed,
  }) = _NoteAggregation;

  factory NoteAggregation.fromJson(Map<String, dynamic> json) => _$NoteAggregationFromJson(json);
}

@freezed
class DietAggregation with _$DietAggregation {
  const factory DietAggregation({
    required String date,
    @Default(0) int totalCalories,
    @Default(0) int totalProtein,
    @Default(0) int totalCarbohydrates,
    @Default(0) int totalFat,
  }) = _DietAggregation;

  factory DietAggregation.fromJson(Map<String, dynamic> json) => _$DietAggregationFromJson(json);
}

@freezed
class UserStats with _$UserStats {
  const factory UserStats({
    @Default(0) int streak,
    // Add more stats as needed
  }) = _UserStats;

  factory UserStats.fromJson(Map<String, dynamic> json) => _$UserStatsFromJson(json);
}

@freezed
class AnalyticsState with _$AnalyticsState {
  const factory AnalyticsState({
    @Default(false) bool isLoading,
    String? error,
    @Default([]) List<TaskAggregation> taskTrends,
    @Default([]) List<NoteAggregation> noteTrends,
    @Default([]) List<DietAggregation> dietTrends,
    UserStats? stats,
    @Default('7d') String selectedPeriod,
  }) = _AnalyticsState;
}
