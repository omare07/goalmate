import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_list_item.dart';

class TaskCalendarView extends ConsumerStatefulWidget {
  const TaskCalendarView({super.key});

  @override
  ConsumerState<TaskCalendarView> createState() => _TaskCalendarViewState();
}

class _TaskCalendarViewState extends ConsumerState<TaskCalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime(_focusedDay.year, _focusedDay.month, _focusedDay.day);
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);

    return Column(
      children: [
        // Calendar Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1);
                  });
                },
              ),
              Text(
                DateFormat('MMMM yyyy').format(_focusedDay),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1);
                  });
                },
              ),
            ],
          ),
        ),

        // Days Grid
        Expanded(
          child: tasksAsync.when(
            data: (tasks) {
               return Column(
                 children: [
                    _buildMonthGrid(tasks),
                    const Divider(),
                    Expanded(child: _buildSelectedDayTasks(tasks)),
                 ],
               );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid(List<Task> tasks) {
      final daysInMonth = DateUtils.getDaysInMonth(_focusedDay.year, _focusedDay.month);
      final firstDayOfMonth = DateTime(_focusedDay.year, _focusedDay.month, 1);
      final firstWeekday = firstDayOfMonth.weekday; // 1 = Mon, 7 = Sun
      
      // Adjust for Sunday start if needed (Material usually Mon)
      // Let's assume Mon start for grid.
      
      return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
          itemCount: daysInMonth + (firstWeekday - 1),
          itemBuilder: (context, index) {
              if (index < firstWeekday - 1) {
                  return const SizedBox();
              }
              final day = index - (firstWeekday - 1) + 1;
              final date = DateTime(_focusedDay.year, _focusedDay.month, day);
              
              // Check tasks
              final tasksForDay = tasks.where((t) => 
                  t.dueDate != null && isSameDay(t.dueDate!, date)
              ).toList();
              
              final isSelected = _selectedDay != null && isSameDay(_selectedDay!, date);
              
              return GestureDetector(
                  onTap: () => setState(() => _selectedDay = date),
                  child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                          borderRadius: BorderRadius.circular(8),
                          border: isSameDay(date, DateTime.now()) ? Border.all(color: Theme.of(context).colorScheme.primary) : null,
                      ),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Text(day.toString()),
                              if (tasksForDay.isNotEmpty)
                                  Container(
                                      width: 6, height: 6,
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.secondary,
                                          shape: BoxShape.circle,
                                      ),
                                  ),
                          ],
                      ),
                  ),
              );
          },
      );
  }
  
  Widget _buildSelectedDayTasks(List<Task> tasks) {
      if (_selectedDay == null) return const Center(child: Text('Select a day'));
      
      final dayTasks = tasks.where((t) => 
          t.dueDate != null && isSameDay(t.dueDate!, _selectedDay!)
      ).toList();
      
      if (dayTasks.isEmpty) {
           return const Center(child: Text('No tasks for this day'));
      }
      
      return ListView.builder(
          itemCount: dayTasks.length,
          itemBuilder: (context, index) => TaskListItem(task: dayTasks[index]),
      );
  }

  bool isSameDay(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
