import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notification_provider.dart';
import 'notification_model.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(notificationProvider.notifier).fetchNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.notifications.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No notifications yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: state.notifications.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final notification = state.notifications[index];
                    return NotificationItem(notification: notification);
                  },
                ),
    );
  }
}

class NotificationItem extends ConsumerWidget {
  final NotificationModel notification;

  const NotificationItem({super.key, required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUnread = notification.status != 'read';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getCategoryColor(notification.type).withOpacity(0.1),
        child: Icon(
          _getCategoryIcon(notification.type),
          color: _getCategoryColor(notification.type),
        ),
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notification.body),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM d, h:mm a').format(notification.createdAt),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      trailing: isUnread
          ? Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            )
          : null,
      onTap: () {
        if (isUnread) {
          ref.read(notificationProvider.notifier).markAsRead(notification.id);
        }
        // Handle deep linking based on type/data
      },
    );
  }

  IconData _getCategoryIcon(String type) {
    switch (type) {
      case 'task_reminder':
        return Icons.check_circle_outline;
      case 'meal_reminder':
        return Icons.restaurant;
      case 'daily_summary':
        return Icons.summarize;
      default:
        return Icons.notifications;
    }
  }

  Color _getCategoryColor(String type) {
    switch (type) {
      case 'task_reminder':
        return Colors.blue;
      case 'meal_reminder':
        return Colors.green;
      case 'daily_summary':
        return Colors.purple;
      default:
        return Colors.orange;
    }
  }
}
