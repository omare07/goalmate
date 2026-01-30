import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notification_model.dart';
// Note: In a real app we'd fetch from API. For now we use some mock logic or 
// stay prepared for API integration.

class NotificationState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? error;

  NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
  });

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  NotificationNotifier() : super(NotificationState());

  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: true);
    try {
      // Mock fetching for now or call API
      // final response = await dio.get('/notifications');
      state = state.copyWith(isLoading: false, notifications: []);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markAsRead(String id) async {
    // API call then update state locally
    state = state.copyWith(
      notifications: state.notifications.map((n) {
        if (n.id == id) {
          return n.copyWith(status: 'read', readAt: DateTime.now());
        }
        return n;
      }).toList(),
    );
  }

  Future<void> markAllAsRead() async {
    state = state.copyWith(
      notifications: state.notifications.map((n) {
        return n.copyWith(status: 'read', readAt: DateTime.now());
      }).toList(),
    );
  }
}

final notificationProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier();
});
