// User Model
// Represents authenticated user data

import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String name,
    String? avatarUrl,
    @Default(false) bool isVerified,
    @Default(true) bool isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    required String id,
    required String userId,
    @Default('balanced') String aiConversationStyle,
    @Default('smart') String aiConfirmationMode,
    @Default(true) bool taskAlerts,
    @Default(true) bool mealReminders,
    @Default(true) bool dailySummary,
    String? quietHoursStart,
    String? quietHoursEnd,
    @Default(true) bool voiceInputEnabled,
    @Default(false) bool voiceOutputEnabled,
    @Default('system') String theme,
    @Default('MMM d, yyyy') String dateFormat,
    @Default('h:mm a') String timeFormat,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}
