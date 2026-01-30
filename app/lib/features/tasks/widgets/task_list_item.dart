import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'package:intl/intl.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;

  const TaskListItem({
    super.key,
    required this.task,
    this.onToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Determine status color
    Color statusColor = Colors.grey;
    if (task.priority == 'high') statusColor = Colors.red;
    else if (task.priority == 'medium') statusColor = Colors.orange;
    else if (task.priority == 'low') statusColor = Colors.green;

    final isCompleted = task.status == 'completed';

    return ListTile(
      leading: Checkbox(
        value: isCompleted,
        onChanged: (_) => onToggle?.call(),
        shape: const CircleBorder(),
      ),
      title: Text(
        task.title,
        style: TextStyle(
          decoration: isCompleted ? TextDecoration.lineThrough : null,
          color: isCompleted ? Colors.grey : null,
        ),
      ),
      subtitle: task.description != null ? Text(task.description!, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (task.isTimeSensitive && task.dueTime != null)
             Text(task.dueTime!, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
          const SizedBox(width: 8),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          )
        ],
      ),
      onTap: onTap,
    );
  }
}
