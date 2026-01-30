/// Daily Summary Card widget for Dashboard
///
/// Displays 3 stat boxes: Calories, Tasks, Notes with progress indicators.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../../navigation/navigation_provider.dart';
import '../../../core/theme/app_spacing.dart';

/// Daily summary card with 3 stat boxes
class DailySummaryCard extends ConsumerWidget {
  const DailySummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusMd,
        side: BorderSide(
          color: theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Padding(
        padding: AppSpacing.cardPaddingAll,
        child: Row(
          children: [
            Expanded(
              child: _StatBox(
                label: 'Calories',
                value: '${state.caloriesConsumed}',
                subValue: '/ ${state.calorieGoal}',
                progress: state.calorieProgress.clamp(0.0, 1.0),
                progressColor: state.isOverCalorieGoal
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
                onTap: () {
                  ref.read(navigationProvider.notifier).goToDiet();
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatBox(
                label: 'Tasks',
                value: '${state.tasksCompleted}',
                subValue: '/ ${state.tasksTotal} done',
                progress: state.taskProgress,
                progressColor: theme.colorScheme.secondary,
                onTap: () {
                  ref.read(navigationProvider.notifier).goToTasks();
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatBox(
                label: 'Notes',
                value: '${state.notesCreatedToday}',
                subValue: 'today',
                progress: null, // No progress for notes
                progressColor: theme.colorScheme.tertiary,
                onTap: () {
                  ref.read(navigationProvider.notifier).goToNotes();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual stat box widget
class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String subValue;
  final double? progress;
  final Color progressColor;
  final VoidCallback onTap;

  const _StatBox({
    required this.label,
    required this.value,
    required this.subValue,
    required this.progress,
    required this.progressColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.radiusSm,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            // Progress ring or icon
            if (progress != null)
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 4,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    ),
                    Center(
                      child: Text(
                        '${(progress! * 100).round()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: progressColor,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.note,
                    color: progressColor,
                    size: 24,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            // Value
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  TextSpan(text: value),
                  TextSpan(
                    text: ' $subValue',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            // Label
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
