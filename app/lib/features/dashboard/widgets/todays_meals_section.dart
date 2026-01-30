/// Today's Meals Section widget for Dashboard
///
/// Displays meal slots with logged calories or "Not logged" status.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_provider.dart';
import '../../navigation/navigation_provider.dart';
import '../../../core/theme/app_spacing.dart';

/// Today's meals section
class TodaysMealsSection extends ConsumerWidget {
  const TodaysMealsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Meals',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // Navigate to chat for meal logging
                ref.read(navigationProvider.notifier).goToChat();
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Log Meal'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Meal slots
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.todaysMeals.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final meal = state.todaysMeals[index];
              return _MealSlotCard(meal: meal);
            },
          ),
        ),
      ],
    );
  }
}

/// Individual meal slot card
class _MealSlotCard extends ConsumerWidget {
  final MealData meal;

  const _MealSlotCard({required this.meal});

  IconData _getMealIcon(String name) {
    switch (name.toLowerCase()) {
      case 'breakfast':
        return Icons.wb_sunny_outlined;
      case 'lunch':
        return Icons.light_mode_outlined;
      case 'dinner':
        return Icons.dark_mode_outlined;
      case 'snacks':
        return Icons.cookie_outlined;
      default:
        return Icons.restaurant_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () {
        if (meal.isLogged) {
          // Navigate to diet detail
          ref.read(navigationProvider.notifier).goToDiet();
        } else {
          // Navigate to chat to log meal
          ref.read(navigationProvider.notifier).goToChat();
        }
      },
      borderRadius: AppRadius.radiusMd,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: meal.isLogged
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
              : theme.colorScheme.surfaceContainerLowest,
          borderRadius: AppRadius.radiusMd,
          border: Border.all(
            color: meal.isLogged
                ? theme.colorScheme.primary.withValues(alpha: 0.3)
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getMealIcon(meal.name),
              color: meal.isLogged
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              meal.name,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              meal.isLogged ? '${meal.calories} cal' : 'Not logged',
              style: theme.textTheme.bodySmall?.copyWith(
                color: meal.isLogged
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: meal.isLogged ? FontWeight.w500 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
