import 'package:flutter/material.dart';
import '../../../data/models/meal_log.dart';

class MealSectionCard extends StatelessWidget {
  final MealLog? meal;
  final String mealType;
  final VoidCallback onAddFood;
  final VoidCallback? onEdit;

  const MealSectionCard({
    super.key,
    this.meal,
    required this.mealType,
    required this.onAddFood,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasItems = meal != null && (meal!.items?.isNotEmpty ?? false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: hasItems ? onEdit : onAddFood,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        _getMealIcon(mealType),
                        color: Theme.of(context).primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _getMealLabel(mealType),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  if (hasItems)
                    Text(
                      '${meal!.totalCalories.toStringAsFixed(0)} cal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                ],
              ),
              if (hasItems) ...[
                const SizedBox(height: 12),
                ...meal!.items!.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.foodItem?.displayName ?? 'Unknown food',
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${item.calories.toStringAsFixed(0)} cal',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MacroChip(
                      label: 'P: ${meal!.totalProtein.toStringAsFixed(0)}g',
                      color: Colors.blue.shade100,
                    ),
                    const SizedBox(width: 8),
                    _MacroChip(
                      label: 'C: ${meal!.totalCarbohydrates.toStringAsFixed(0)}g',
                      color: Colors.orange.shade100,
                    ),
                    const SizedBox(width: 8),
                    _MacroChip(
                      label: 'F: ${meal!.totalFat.toStringAsFixed(0)}g',
                      color: Colors.purple.shade100,
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tap to add food',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getMealIcon(String type) {
    switch (type.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }

  String _getMealLabel(String type) {
    return type[0].toUpperCase() + type.substring(1).toLowerCase();
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MacroChip({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
