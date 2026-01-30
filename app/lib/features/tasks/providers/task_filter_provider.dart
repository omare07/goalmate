import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../models/task_model.dart';
import 'task_provider.dart';

part 'task_filter_provider.freezed.dart';
part 'task_filter_provider.g.dart';

@freezed
class TaskFilterState with _$TaskFilterState {
  const factory TaskFilterState({
    String? searchQuery,
    String? status, // 'pending', 'completed'
    String? priority, // 'low', 'medium', 'high'
    bool? isTimeSensitive,
    @Default('date') String sortBy, // 'date', 'priority'
  }) = _TaskFilterState;
}

@riverpod
class TaskFilter extends _$TaskFilter {
  @override
  TaskFilterState build() {
    return const TaskFilterState();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatus(String? status) {
    state = state.copyWith(status: status);
  }
  
  void setPriority(String? priority) {
    state = state.copyWith(priority: priority);
  }

  void setSortBy(String sortBy) {
    state = state.copyWith(sortBy: sortBy);
  }
  
  void clearFilters() {
      state = const TaskFilterState();
  }
}

@riverpod
List<Task> filteredTasks(FilteredTasksRef ref) {
  final tasksAsync = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterProvider);

  if (!tasksAsync.hasValue) return [];

  var tasks = tasksAsync.value!;

  // 1. Status Filter
  if (filter.status != null) {
      tasks = tasks.where((t) => t.status == filter.status).toList();
  }
  
  // 2. Priority Filter
  if (filter.priority != null) {
      tasks = tasks.where((t) => t.priority == filter.priority).toList();
  }

  // 3. Search
  if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
      final q = filter.searchQuery!.toLowerCase();
      tasks = tasks.where((t) => t.title.toLowerCase().contains(q) || (t.description?.toLowerCase().contains(q) ?? false)).toList();
  }

  // 4. Sort
  tasks.sort((a, b) {
      if (filter.sortBy == 'priority') {
          // high > medium > low
          final pA = _priorityValue(a.priority);
          final pB = _priorityValue(b.priority);
          return pB.compareTo(pA); // Descending
      } else {
          // Date (asc)
          // Handle null dates (put at end)
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
      }
  });

  return tasks;
}

int _priorityValue(String p) {
    switch (p) {
        case 'high': return 3;
        case 'medium': return 2;
        case 'low': return 1;
        default: return 0;
    }
}
