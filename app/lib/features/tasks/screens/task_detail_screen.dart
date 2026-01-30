import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final Task? task; // null for new task

  const TaskDetailScreen({super.key, this.task});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  late String _priority;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  bool _isTimeSensitive = false;
  bool _isRecurring = false;
  String? _recurringPattern;
  int? _notifyBefore;
  List<Subtask> _subtasks = [];

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? 'medium';
    _dueDate = t?.dueDate;
    if (t?.dueTime != null) {
        final parts = t!.dueTime!.split(':');
        if (parts.length == 2) {
             _dueTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        }
    }
    _isTimeSensitive = t?.isTimeSensitive ?? false;
    _isRecurring = t?.isRecurring ?? false;
    _recurringPattern = t?.recurringPattern;
    _notifyBefore = t?.notifyBefore;
    _subtasks = t?.subtasks.toList() ?? [];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text;
    final description = _descriptionController.text.isEmpty ? null : _descriptionController.text;
    
    final timeStr = _dueTime != null 
        ? '${_dueTime!.hour.toString().padLeft(2, '0')}:${_dueTime!.minute.toString().padLeft(2, '0')}'
        : null;

    final newTask = Task(
        id: widget.task?.id ?? '', // ID handled by backend for creates usually, but model requires it. We might need logic here. 
        // Actually, for Create, we send data without ID to backend, and backend returns full object.
        // My Task model requires ID. I'll need a way to mock it or handle it.
        // Ideally, my provider `addTask` takes a `Task` or `Map`. 
        // Let's assume for now we construct a Task object, but ignore ID on create in service.
        title: title,
        description: description,
        priority: _priority,
        dueDate: _dueDate,
        dueTime: timeStr,
        isTimeSensitive: _isTimeSensitive,
        isRecurring: _isRecurring,
        recurringPattern: _recurringPattern,
        notifyBefore: _notifyBefore,
        subtasks: _subtasks,
    );

    try {
        if (widget.task == null) {
            await ref.read(tasksProvider.notifier).addTask(newTask);
        } else {
            // Since we can't properly update partial subtasks without backend logic mapping, 
            // for now we trust `updateTask` to handle it or we implement specific subtask endpoints later.
            // But provider needs updateTask exposed.
             await ref.read(tasksProvider.notifier).updateTask(newTask);
        }
        if (mounted) Navigator.pop(context);
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _deleteTask() async {
      final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
              title: const Text('Delete Task'),
              content: const Text('Are you sure?'),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
              ],
          ),
      );
      
      if (confirm == true && widget.task != null) {
          await ref.read(tasksProvider.notifier).deleteTask(widget.task!.id);
          if (mounted) Navigator.pop(context);
      }
  }

  void _addSubtaskDialog() {
      final controller = TextEditingController();
      showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
              title: const Text('Add Subtask'),
              content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Title')),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  TextButton(onPressed: () {
                      if (controller.text.isNotEmpty) {
                          setState(() {
                              _subtasks.add(Subtask(
                                  id: 'new_${DateTime.now().millisecondsSinceEpoch}', 
                                  title: controller.text,
                              ));
                          });
                          Navigator.pop(ctx);
                      }
                  }, child: const Text('Add')),
              ],
          ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'New Task' : 'Edit Task'),
        actions: [
            if (widget.task != null)
                IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: _deleteTask,
                ),
            TextButton(
                onPressed: _saveTask, 
                child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.isEmpty ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            
            // Priority
            DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                items: const [
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                ],
                onChanged: (val) => setState(() => _priority = val!),
            ),
            const SizedBox(height: 16),

            // Date & Time
            Row(
                children: [
                    Expanded(
                        child: OutlinedButton.icon(
                            onPressed: () async {
                                final date = await showDatePicker(
                                    context: context, 
                                    initialDate: _dueDate ?? DateTime.now(), 
                                    firstDate: DateTime.now().subtract(const Duration(days: 365)), 
                                    lastDate: DateTime.now().add(const Duration(days: 365*5))
                                );
                                if (date != null) setState(() => _dueDate = date);
                            }, 
                            icon: const Icon(Icons.calendar_today), 
                            label: Text(_dueDate == null ? 'Set Date' : DateFormat('MMM d, y').format(_dueDate!)),
                        ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                        child: OutlinedButton.icon(
                            onPressed: () async {
                                final time = await showTimePicker(
                                    context: context, 
                                    initialTime: _dueTime ?? TimeOfDay.now()
                                );
                                if (time != null) setState(() => _dueTime = time);
                            }, 
                            icon: const Icon(Icons.access_time), 
                            label: Text(_dueTime == null ? 'Set Time' : _dueTime!.format(context)),
                        ),
                    ),
                ],
            ),
            
            SwitchListTile(
                title: const Text('Time Sensitive'),
                subtitle: const Text('Notify me exactly at this time'),
                value: _isTimeSensitive,
                onChanged: (val) => setState(() => _isTimeSensitive = val),
            ),
            
            SwitchListTile(
                title: const Text('Recurring'),
                value: _isRecurring,
                onChanged: (val) => setState(() => _isRecurring = val),
            ),
            
                TextFormField(
                    initialValue: _recurringPattern,
                    decoration: const InputDecoration(labelText: 'Pattern (e.g. daily)'),
                    onChanged: (val) => _recurringPattern = val,
                ),
            
            if (_isTimeSensitive) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<int?>(
                    value: _notifyBefore,
                    decoration: const InputDecoration(labelText: 'Reminder', border: OutlineInputBorder()),
                    items: const [
                        DropdownMenuItem(value: null, child: Text('At time of event')),
                        DropdownMenuItem(value: 5, child: Text('5 minutes before')),
                        DropdownMenuItem(value: 15, child: Text('15 minutes before')),
                        DropdownMenuItem(value: 30, child: Text('30 minutes before')),
                        DropdownMenuItem(value: 60, child: Text('1 hour before')),
                    ],
                    onChanged: (val) => setState(() => _notifyBefore = val),
                 ),
            ],

            const SizedBox(height: 24),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                    Text('Subtasks', style: Theme.of(context).textTheme.titleMedium),
                    IconButton(onPressed: _addSubtaskDialog, icon: const Icon(Icons.add_circle_outline)),
                ],
            ),
            ..._subtasks.map((s) => CheckboxListTile(
                value: s.isCompleted, 
                title: Text(s.title),
                onChanged: (val) {
                    setState(() {
                         // Simple toggle for local state
                         final index = _subtasks.indexOf(s);
                         _subtasks[index] = s.copyWith(isCompleted: val ?? false);
                    });
                },
                secondary: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => setState(() => _subtasks.remove(s)),
                ),
            )),
            
            const SizedBox(height: 24),
            Text('Linked Notes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            // Placeholder for notes list
             OutlinedButton.icon(
                onPressed: () {
                    // Open note selection modal
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note linking coming soon')));
                },
                icon: const Icon(Icons.link),
                label: const Text('Link a Note'),
            ),
          ],
        ),
      ),
    );
  }
}
