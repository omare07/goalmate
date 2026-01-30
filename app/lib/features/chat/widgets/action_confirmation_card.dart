import 'package:flutter/material.dart';

/// Action confirmation card shown when AI creates notes, tasks, or logs food
class ActionConfirmationCard extends StatelessWidget {
  final String actionType;
  final String title;
  final String? subtitle;
  final Map<String, dynamic>? details;
  final VoidCallback? onUndo;
  final VoidCallback? onEdit;
  final VoidCallback? onDismiss;

  const ActionConfirmationCard({
    super.key,
    required this.actionType,
    required this.title,
    this.subtitle,
    this.details,
    this.onUndo,
    this.onEdit,
    this.onDismiss,
  });

  IconData get _icon {
    switch (actionType) {
      case 'create_note':
        return Icons.note_add;
      case 'create_task':
        return Icons.task_alt;
      case 'log_food':
        return Icons.restaurant;
      case 'set_reminder':
        return Icons.alarm;
      default:
        return Icons.check_circle;
    }
  }

  Color _getColor(BuildContext context) {
    final theme = Theme.of(context);
    switch (actionType) {
      case 'create_note':
        return Colors.blue;
      case 'create_task':
        return Colors.green;
      case 'log_food':
        return Colors.orange;
      case 'set_reminder':
        return Colors.purple;
      default:
        return theme.colorScheme.primary;
    }
  }

  String get _actionLabel {
    switch (actionType) {
      case 'create_note':
        return 'Note Created';
      case 'create_task':
        return 'Task Created';
      case 'log_food':
        return 'Food Logged';
      case 'set_reminder':
        return 'Reminder Set';
      default:
        return 'Action Completed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColor(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(_icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _actionLabel,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    icon: Icon(Icons.close, size: 18, color: color),
                    onPressed: onDismiss,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],

                // Details
                if (details != null && details!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...details!.entries.map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Text(
                                '${entry.key}:',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                entry.value.toString(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),

          // Action buttons
          if (onUndo != null || onEdit != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: color.withValues(alpha: 0.2)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onUndo != null)
                    TextButton.icon(
                      onPressed: onUndo,
                      icon: const Icon(Icons.undo, size: 16),
                      label: const Text('Undo'),
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
                  if (onEdit != null) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit'),
                      style: TextButton.styleFrom(
                        foregroundColor: color,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A compact inline action chip to show in message bubbles
class ActionChipInline extends StatelessWidget {
  final String actionType;
  final String title;
  final VoidCallback? onTap;

  const ActionChipInline({
    super.key,
    required this.actionType,
    required this.title,
    this.onTap,
  });

  IconData get _icon {
    switch (actionType) {
      case 'create_note':
        return Icons.note;
      case 'create_task':
        return Icons.check_circle;
      case 'log_food':
        return Icons.restaurant;
      case 'set_reminder':
        return Icons.alarm;
      default:
        return Icons.check;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon,
              size: 14,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
