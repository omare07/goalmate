/// Dashboard Screen for GoalMate app
///
/// Main home screen showing unified overview of all features.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:goalmate_app/features/dashboard/providers/dashboard_provider.dart';
import 'package:goalmate_app/features/dashboard/widgets/daily_summary_card.dart';
import 'package:goalmate_app/features/dashboard/widgets/upcoming_tasks_section.dart';
import 'package:goalmate_app/features/dashboard/widgets/todays_meals_section.dart';
import 'package:goalmate_app/features/dashboard/widgets/recent_notes_section.dart';
import 'package:goalmate_app/features/dashboard/widgets/streak_progress_section.dart';
import 'package:goalmate_app/features/auth/providers/auth_provider.dart';
import 'package:goalmate_app/features/auth/screens/login_screen.dart';
import 'package:goalmate_app/features/settings/screens/voice_settings_screen.dart';
import '../../../core/theme/app_spacing.dart';
import '../../chat/providers/conversation_provider.dart';
import '../../chat/providers/conversation_provider.dart';
import '../../../widgets/food_camera_button.dart';
import '../../diet/screens/food_camera_screen.dart';

/// Dashboard screen - central hub for all features
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  /// Get time-based greeting
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);
    final dateFormat = DateFormat('EEEE, MMMM d');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GoalMate',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          // User avatar with menu
          PopupMenuButton<String>(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                user?.name.isNotEmpty == true
                    ? user!.name[0].toUpperCase()
                    : 'U',
                style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onSelected: (value) async {
              if (value == 'logout') {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              } else if (value == 'settings') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const VoiceSettingsScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'User',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      user?.email ?? '',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(dashboardProvider.notifier).refresh();
        },
        child: dashboardState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: AppSpacing.pagePaddingAll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting section
                    Text(
                      '${_getGreeting()}, ${dashboardState.userName}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      dateFormat.format(DateTime.now()),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Daily summary card
                    const DailySummaryCard(),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Upcoming tasks section
                    const UpcomingTasksSection(),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Today's meals section
                    const TodaysMealsSection(),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Recent notes section
                    const RecentNotesSection(),

                    const SizedBox(height: AppSpacing.sectionSpacing),

                    // Streak and progress section
                    const StreakProgressSection(),

                    // Bottom padding for FAB
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
      floatingActionButton: const FoodCameraButton(),
    );
  }
}
