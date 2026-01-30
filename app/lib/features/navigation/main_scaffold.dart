import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:goalmate_app/features/navigation/navigation_provider.dart';
import 'package:goalmate_app/features/navigation/bottom_nav_bar.dart';
import 'package:goalmate_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:goalmate_app/features/dashboard/widgets/quick_action_fab.dart';
import 'package:goalmate_app/features/chat/screens/conversation_list_screen.dart';
import 'package:goalmate_app/features/tasks/screens/tasks_screen.dart';
import 'package:goalmate_app/features/notes/screens/notes_list_screen.dart';
import 'package:goalmate_app/features/diet/screens/daily_diet_screen.dart';
import 'package:goalmate_app/services/voice_service.dart';
import 'package:goalmate_app/widgets/voice_recording_overlay.dart';

/// Main scaffold with bottom navigation and tab content
class MainScaffold extends ConsumerWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentTabIndexProvider);
    final voiceState = ref.watch(voiceProvider);

    // Reset voice recording if user switches tabs
    ref.listen(currentTabIndexProvider, (previous, next) {
      if (previous != next) {
        ref.read(voiceProvider.notifier).cancelRecording();
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: currentIndex,
            children: const [
              // Tab 0: Home/Dashboard
              DashboardScreen(),
              // Tab 1: Chat
              ConversationListScreen(),
              // Tab 2: Tasks
              TasksScreen(),
              // Tab 3: Diet
              DailyDietScreen(),
              // Tab 4: Notes
              NotesListScreen(),
            ],
          ),
          
          // Global Voice Recording Overlay
          if (voiceState.state == VoiceRecordingState.recording)
            const VoiceRecordingOverlay(),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(),
      floatingActionButton: currentIndex == 0 ? const QuickActionFab() : null,
    );
  }
}
