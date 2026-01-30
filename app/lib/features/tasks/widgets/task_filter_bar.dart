import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_filter_provider.dart';

class TaskFilterBar extends ConsumerWidget {
  const TaskFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final notifier = ref.read(taskFilterProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            onChanged: (val) => notifier.setSearchQuery(val),
          ),
          const SizedBox(height: 8),
          
          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Sort Button
                PopupMenuButton<String>(
                    icon: Icon(Icons.sort, color: Theme.of(context).colorScheme.primary),
                    onSelected: (val) => notifier.setSortBy(val),
                    itemBuilder: (context) => [
                        const PopupMenuItem(value: 'date', child: Text('Sort by Date')),
                        const PopupMenuItem(value: 'priority', child: Text('Sort by Priority')),
                    ],
                ),
                const SizedBox(width: 8),
                
                // Priority Chips
                _FilterChip(
                    label: 'All', 
                    isSelected: filter.priority == null, 
                    onSelected: () => notifier.setPriority(null)
                ),
                _FilterChip(
                    label: 'High', 
                    isSelected: filter.priority == 'high', 
                    onSelected: () => notifier.setPriority('high'),
                    color: Colors.red.withValues(alpha: 0.2),
                ),
                _FilterChip(
                    label: 'Medium', 
                    isSelected: filter.priority == 'medium', 
                    onSelected: () => notifier.setPriority('medium'),
                    color: Colors.orange.withValues(alpha: 0.2),
                ),
                _FilterChip(
                    label: 'Low', 
                    isSelected: filter.priority == 'low', 
                    onSelected: () => notifier.setPriority('low'),
                    color: Colors.green.withValues(alpha: 0.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final Color? color;

  const _FilterChip({
    required this.label, 
    required this.isSelected, 
    required this.onSelected,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        backgroundColor: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
        checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
