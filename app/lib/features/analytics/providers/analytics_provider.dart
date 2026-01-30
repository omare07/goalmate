import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../config/app_config.dart';
import '../../../core/utils/logger.dart';
import '../models/analytics_model.dart';

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  AnalyticsNotifier() : super(const AnalyticsState());

  Future<void> fetchAnalytics(String userId, {String period = '7d'}) async {
    state = state.copyWith(isLoading: true, error: null, selectedPeriod: period);

    if (AppConfig.forceMockData) {
      await Future.delayed(const Duration(milliseconds: 800));
      _setMockData(period);
      return;
    }

    try {
      final endDate = DateTime.now().toIso8601String().split('T')[0];
      final days = period == '7d' ? 7 : (period == '30d' ? 30 : 90);
      final startDate = DateTime.now().subtract(Duration(days: days)).toIso8601String().split('T')[0];

      final results = await Future.wait([
        http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/analytics/tasks/aggregation?userId=$userId&startDate=$startDate&endDate=$endDate')),
        http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/analytics/diet/aggregation?userId=$userId&startDate=$startDate&endDate=$endDate')),
        http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/analytics/notes/aggregation?userId=$userId&startDate=$startDate&endDate=$endDate')),
        http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/analytics/stats?userId=$userId')),
      ]);

      if (results.every((r) => r.statusCode == 200)) {
        final taskData = jsonDecode(results[0].body)['data'] as List;
        final dietData = jsonDecode(results[1].body)['data'] as List;
        final noteData = jsonDecode(results[2].body)['data'] as List;
        final statsData = jsonDecode(results[3].body)['data'];

        state = state.copyWith(
          isLoading: false,
          taskTrends: taskData.map((e) => TaskAggregation.fromJson(e)).toList(),
          dietTrends: dietData.map((e) => DietAggregation.fromJson(e)).toList(),
          noteTrends: noteData.map((e) => NoteAggregation.fromJson(e)).toList(),
          stats: UserStats.fromJson(statsData),
        );
      } else {
        state = state.copyWith(isLoading: false, error: 'Failed to fetch analytics data');
      }
    } catch (e) {
      AppLogger.error('Error fetching analytics', e);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _setMockData(String period) {
    final days = period == '7d' ? 7 : (period == '30d' ? 30 : 90);
    final now = DateTime.now();

    final taskTrends = List.generate(days, (i) {
      final date = now.subtract(Duration(days: days - 1 - i));
      return TaskAggregation(
        date: date.toIso8601String().split('T')[0],
        tasksCreated: 5 + (i % 3),
        tasksCompleted: 3 + (i % 4),
        completionRate: (3 + (i % 4)) / (5 + (i % 3)),
        productiveHours: [9, 10, 14, 15],
      );
    });

    final dietTrends = List.generate(days, (i) {
      final date = now.subtract(Duration(days: days - 1 - i));
      return DietAggregation(
        date: date.toIso8601String().split('T')[0],
        totalCalories: 1800 + (i * 50) % 600,
        totalProtein: 80 + (i * 5) % 40,
        totalCarbohydrates: 200 + (i * 10) % 100,
        totalFat: 60 + (i * 2) % 30,
      );
    });

    final noteTrends = List.generate(days, (i) {
      final date = now.subtract(Duration(days: days - 1 - i));
      return NoteAggregation(
        date: date.toIso8601String().split('T')[0],
        notesCreated: (i % 5 == 0) ? 0 : 1 + (i % 3),
        totalWordCount: (i % 5 == 0) ? 0 : 200 + (i * 50) % 1000,
        tagsUsed: ['work', 'personal'],
        categoriesUsed: ['Project A'],
      );
    });

    state = state.copyWith(
      isLoading: false,
      taskTrends: taskTrends,
      dietTrends: dietTrends,
      noteTrends: noteTrends,
      stats: const UserStats(streak: 5),
    );
  }

  void setPeriod(String period) {
    state = state.copyWith(selectedPeriod: period);
  }
}

final analyticsProvider = StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  return AnalyticsNotifier();
});
