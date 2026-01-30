import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/tasks/models/task_model.dart';
import 'package:goalmate_app/features/tasks/widgets/task_list_view.dart';
import 'package:goalmate_app/features/tasks/widgets/task_filter_bar.dart';
import 'package:goalmate_app/features/tasks/widgets/task_calendar_view.dart';
import 'package:goalmate_app/features/tasks/screens/task_detail_screen.dart';
import 'package:goalmate_app/features/chat/providers/conversation_provider.dart';
import 'package:goalmate_app/widgets/voice_button.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';
import 'package:goalmate_app/widgets/voice_transcription_editor.dart';
import 'package:goalmate_app/services/voice_service.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isCalendarView = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        elevation: 0,
        actions: [
            IconButton(
                icon: Icon(_isCalendarView ? Icons.list : Icons.calendar_month),
                onPressed: () => setState(() => _isCalendarView = !_isCalendarView),
            ),
        ],
        bottom: !_isCalendarView ? TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'Upcoming'),
            Tab(text: 'All'),
            Tab(text: 'Completed'),
          ],
        ) : null,
      ),
      body: _isCalendarView 
        ? const TaskCalendarView()
        : Column(
        children: [
            const TaskFilterBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  TaskListView(filterType: TaskFilterType.today),
                  TaskListView(filterType: TaskFilterType.upcoming),
                  TaskListView(filterType: TaskFilterType.all),
                  TaskListView(filterType: TaskFilterType.completed),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VoiceButton(
            onTranscriptionComplete: () {
              final voiceState = ref.read(voiceProvider);
              if (voiceState.transcription != null) {
                _handleVoiceTranscription(voiceState.transcription!);
              }
            },
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TaskDetailScreen()),
              );
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  void _handleVoiceTranscription(String text) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VoiceTranscriptionEditor(
        initialText: text,
        onConfirm: (editedText) {
          Navigator.pop(context);
          // For now, send to the global chat state as a task creation request
          ref.read(chatStateProvider.notifier).sendMessage(
            'global',
            'Create task: $editedText',
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Creating your task...')),
          );
        },
        onCancel: () {
          Navigator.pop(context);
          ref.read(voiceProvider.notifier).reset();
        },
      ),
    );
  }
}
