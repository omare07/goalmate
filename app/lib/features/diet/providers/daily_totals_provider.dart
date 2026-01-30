import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/models/daily_nutrient_total.dart';
import '../services/diet_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../config/app_config.dart';
import '../data/mock_diet_data.dart';

part 'daily_totals_provider.g.dart';

@riverpod
class DailyTotals extends _$DailyTotals {
  String? _currentDate;

  @override
  FutureOr<DailyNutrientTotal?> build({String? date}) async {
    _currentDate = date ?? _formatDate(DateTime.now());
    final userId = ref.watch(authProvider).userId;
    if (userId == null) return null;

    // Try to fetch from backend
    try {
      return await ref.watch(dietServiceProvider).getDailyTotals(
        userId: userId,
        date: _currentDate!,
      );
    } catch (e) {
      // If in development mode and backend fails, return mock data
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock daily totals data');
        }
        return MockDietData.getMockDailyTotals();
      }
      rethrow;
    }
  }

  Future<void> refreshTotals({String? date}) async {
    _currentDate = date ?? _currentDate;
    ref.invalidateSelf();
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
