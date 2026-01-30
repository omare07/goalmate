/// Dashboard state provider for GoalMate app
///
/// Manages dashboard data with mock data for UI development.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mock task model for dashboard display
class MockTask {
  final String id;
  final String title;
  final DateTime dueTime;
  final bool isCompleted;

  const MockTask({
    required this.id,
    required this.title,
    required this.dueTime,
    this.isCompleted = false,
  });
}

/// Mock note model for dashboard display
class MockNote {
  final String id;
  final String title;
  final DateTime createdAt;

  const MockNote({
    required this.id,
    required this.title,
    required this.createdAt,
  });
}

/// Meal logging status
enum MealStatus {
  notLogged,
  logged,
}

/// Meal data for a slot
class MealData {
  final String name;
  final MealStatus status;
  final int? calories;

  const MealData({
    required this.name,
    required this.status,
    this.calories,
  });

  bool get isLogged => status == MealStatus.logged;
}

/// Dashboard state
class DashboardState {
  final String userName;
  final int caloriesConsumed;
  final int calorieGoal;
  final int tasksCompleted;
  final int tasksTotal;
  final int notesCreatedToday;
  final List<MockTask> upcomingTasks;
  final List<MealData> todaysMeals;
  final List<MockNote> recentNotes;
  final int currentStreak;
  final double taskCompletionRate;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.userName = 'User',
    this.caloriesConsumed = 0,
    this.calorieGoal = 2000,
    this.tasksCompleted = 0,
    this.tasksTotal = 0,
    this.notesCreatedToday = 0,
    this.upcomingTasks = const [],
    this.todaysMeals = const [],
    this.recentNotes = const [],
    this.currentStreak = 0,
    this.taskCompletionRate = 0.0,
    this.isLoading = false,
    this.error,
  });

  DashboardState copyWith({
    String? userName,
    int? caloriesConsumed,
    int? calorieGoal,
    int? tasksCompleted,
    int? tasksTotal,
    int? notesCreatedToday,
    List<MockTask>? upcomingTasks,
    List<MealData>? todaysMeals,
    List<MockNote>? recentNotes,
    int? currentStreak,
    double? taskCompletionRate,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      userName: userName ?? this.userName,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
      tasksTotal: tasksTotal ?? this.tasksTotal,
      notesCreatedToday: notesCreatedToday ?? this.notesCreatedToday,
      upcomingTasks: upcomingTasks ?? this.upcomingTasks,
      todaysMeals: todaysMeals ?? this.todaysMeals,
      recentNotes: recentNotes ?? this.recentNotes,
      currentStreak: currentStreak ?? this.currentStreak,
      taskCompletionRate: taskCompletionRate ?? this.taskCompletionRate,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Calculate calorie progress (0.0 to 1.0+)
  double get calorieProgress =>
      calorieGoal > 0 ? caloriesConsumed / calorieGoal : 0.0;

  /// Check if over calorie goal
  bool get isOverCalorieGoal => caloriesConsumed > calorieGoal;

  /// Calculate task progress (0.0 to 1.0)
  double get taskProgress =>
      tasksTotal > 0 ? tasksCompleted / tasksTotal : 0.0;
}

/// Dashboard state notifier
class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(const DashboardState()) {
    _loadMockData();
  }

  /// Load mock data for UI development
  void _loadMockData() {
    state = state.copyWith(isLoading: true);

    // Simulate loading delay
    Future.delayed(const Duration(milliseconds: 300), () {
      final now = DateTime.now();

      state = DashboardState(
        userName: 'Alex',
        caloriesConsumed: 1245,
        calorieGoal: 2000,
        tasksCompleted: 3,
        tasksTotal: 7,
        notesCreatedToday: 5,
        upcomingTasks: [
          MockTask(
            id: '1',
            title: 'Review project proposal',
            dueTime: now.add(const Duration(hours: 1, minutes: 30)),
          ),
          MockTask(
            id: '2',
            title: 'Team standup meeting',
            dueTime: now.add(const Duration(hours: 2)),
          ),
          MockTask(
            id: '3',
            title: 'Submit expense report',
            dueTime: now.add(const Duration(hours: 3)),
          ),
        ],
        todaysMeals: const [
          MealData(name: 'Breakfast', status: MealStatus.logged, calories: 450),
          MealData(name: 'Lunch', status: MealStatus.notLogged),
          MealData(name: 'Dinner', status: MealStatus.notLogged),
          MealData(name: 'Snacks', status: MealStatus.logged, calories: 150),
        ],
        recentNotes: [
          MockNote(
            id: '1',
            title: 'Meeting notes - Q1 planning',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
          MockNote(
            id: '2',
            title: 'Project ideas for mobile app',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
          MockNote(
            id: '3',
            title: 'Reading list for January',
            createdAt: now.subtract(const Duration(days: 2)),
          ),
        ],
        currentStreak: 7,
        taskCompletionRate: 0.85,
        isLoading: false,
      );
    });
  }

  /// Refresh dashboard data
  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    _loadMockData();
  }

  /// Toggle task completion
  void toggleTaskCompletion(String taskId) {
    final updatedTasks = state.upcomingTasks.map((task) {
      if (task.id == taskId) {
        return MockTask(
          id: task.id,
          title: task.title,
          dueTime: task.dueTime,
          isCompleted: !task.isCompleted,
        );
      }
      return task;
    }).toList();

    state = state.copyWith(upcomingTasks: updatedTasks);
  }
}

/// Dashboard provider
final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
