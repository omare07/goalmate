import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_provider.dart';
import '../providers/task_filter_provider.dart';
import 'task_list_item.dart';
import '../models/task_model.dart';

enum TaskFilterType { today, upcoming, all, completed }

class TaskListView extends ConsumerWidget {
  final TaskFilterType filterType;

  const TaskListView({super.key, required this.filterType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch tasks and filters
    final tasksAsync = ref.watch(tasksProvider);
    final filterState = ref.watch(taskFilterProvider);
    
    return tasksAsync.when(
      data: (tasks) {
        // Apply global filters (Search, Priority)
        var filteredList = tasks;
        
        // Search
        if (filterState.searchQuery != null && filterState.searchQuery!.isNotEmpty) {
            final q = filterState.searchQuery!.toLowerCase();
            filteredList = filteredList.where((t) => 
                t.title.toLowerCase().contains(q) || 
                (t.description?.toLowerCase().contains(q) ?? false)
            ).toList();
        }

        // Priority
        if (filterState.priority != null) {
            filteredList = filteredList.where((t) => t.priority == filterState.priority).toList();
        }
        
        // Sorting
        filteredList.sort((a, b) {
             if (filterState.sortBy == 'priority') {
                return _priorityValue(b.priority).compareTo(_priorityValue(a.priority));
             } else {
                 // Date (asc)
                 if (a.dueDate == null && b.dueDate == null) return 0;
                 if (a.dueDate == null) return 1;
                 if (b.dueDate == null) return -1;
                 return a.dueDate!.compareTo(b.dueDate!);
             }
        });

        // Apply View-specific Time Filter (Today, Upcoming...) via _filterTasks
        final finalTasks = _filterTasks(filteredList, filterType);
        
        if (finalTasks.isEmpty) {
          return const Center(child: Text('No tasks found'));
        }

        return ListView.builder(
          itemCount: finalTasks.length,
          itemBuilder: (context, index) {
            return TaskListItem(
              task: finalTasks[index],
              onToggle: () {
                final task = finalTasks[index];
                ref.read(tasksProvider.notifier).toggleTask(task.id, task.status != 'completed');
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  List<Task> _filterTasks(List<Task> tasks, TaskFilterType type) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));

    switch (type) {
      case TaskFilterType.today:
        return tasks.where((t) {
            if (t.status == 'completed') return false; 
            if (t.dueDate == null) return false;
            return t.dueDate!.isBefore(tomorrow); 
        }).toList();
      case TaskFilterType.upcoming:
        return tasks.where((t) {
             if (t.status == 'completed') return false;
             if (t.dueDate == null) return false;
             return t.dueDate!.isAfter(today) && t.dueDate!.isBefore(nextWeek);
        }).toList();
      case TaskFilterType.completed:
        return tasks.where((t) => t.status == 'completed').toList();
      case TaskFilterType.all:
      default:
        return tasks;
    }
  }

  int _priorityValue(String p) {
    switch (p) {
        case 'high': return 3;
        case 'medium': return 2;
        case 'low': return 1;
        default: return 0;
    }
  }
}
