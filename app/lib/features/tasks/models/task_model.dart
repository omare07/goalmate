import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    String? description,
    @Default('medium') String priority,
    @Default('pending') String status,
    DateTime? dueDate,
    String? dueTime,
    @Default(false) bool isTimeSensitive,
    @Default(false) bool isRecurring,
    String? recurringPattern,
    @Default([]) List<String> tags,
    int? notifyBefore,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default([]) List<Subtask> subtasks,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}

@freezed
class Subtask with _$Subtask {
  const factory Subtask({
    required String id,
    required String title,
    @Default(false) bool isCompleted,
    @Default(0) int order,
  }) = _Subtask;

  factory Subtask.fromJson(Map<String, dynamic> json) => _$SubtaskFromJson(json);
}
