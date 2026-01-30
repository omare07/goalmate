import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/analytics/providers/analytics_provider.dart';
import '../features/analytics/models/analytics_model.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For now, we'll reuse the analytics provider or create a separate history provider
    // Since history shows the same events, we'll implement a mock list first
    final List<Map<String, dynamic>> mockEvents = [
      {
        'type': 'TASK_COMPLETED',
        'title': 'Completed: Weekly Review',
        'time': DateTime.now().subtract(const Duration(hours: 2)),
        'icon': Icons.check_circle_outline,
        'color': Colors.green,
      },
      {
        'type': 'MEAL_LOGGED',
        'title': 'Logged: Grilled Chicken Salad',
        'time': DateTime.now().subtract(const Duration(hours: 5)),
        'icon': Icons.restaurant,
        'color': Colors.orange,
      },
      {
        'type': 'NOTE_CREATED',
        'title': 'Created: Brainstorming Session',
        'time': DateTime.now().subtract(const Duration(days: 1)),
        'icon': Icons.description_outlined,
        'color': Colors.blue,
      },
      {
        'type': 'TASK_CREATED',
        'title': 'Created: Buy Groceries',
        'time': DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        'icon': Icons.add_task,
        'color': Colors.purple,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity History'),
      ),
      body: ListView.builder(
        itemCount: mockEvents.length,
        itemBuilder: (context, index) {
          final event = mockEvents[index];
          final time = event['time'] as DateTime;
          
          return Column(
            children: [
              if (index == 0 || !_isSameDay(time, mockEvents[index-1]['time'] as DateTime))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Text(
                        _formatDate(time),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Divider()),
                    ],
                  ),
                ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: (event['color'] as Color).withOpacity(0.1),
                  child: Icon(event['icon'] as IconData, color: event['color'] as Color),
                ),
                title: Text(event['title'] as String),
                subtitle: Text(DateFormat.jm().format(time)),
                trailing: const Icon(Icons.chevron_right, size: 16),
                onPressed: () {
                  // Navigate to specific item detail if needed
                },
              ),
            ],
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(date, now)) return 'Today';
    if (_isSameDay(date, now.subtract(const Duration(days: 1)))) return 'Yesterday';
    return DateFormat('MMMM d, yyyy').format(date);
  }
}
