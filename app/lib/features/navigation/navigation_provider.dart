/// Navigation state provider for GoalMate app
/// 
/// Manages the current bottom navigation tab index.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Navigation tab indices
enum NavigationTab {
  home(0),
  chat(1),
  tasks(2),
  diet(3),
  notes(4);

  const NavigationTab(this.tabIndex);
  final int tabIndex;
}

/// Navigation state holding the current tab index
class NavigationState {
  final int currentIndex;

  const NavigationState({this.currentIndex = 0});

  NavigationState copyWith({int? currentIndex}) {
    return NavigationState(
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
}

/// Navigation state notifier
class NavigationNotifier extends StateNotifier<NavigationState> {
  NavigationNotifier() : super(const NavigationState());

  /// Set the current tab by index
  void setTab(int index) {
    if (index >= 0 && index <= 4) {
      state = state.copyWith(currentIndex: index);
    }
  }

  /// Set the current tab by NavigationTab enum
  void setTabByType(NavigationTab tab) {
    state = state.copyWith(currentIndex: tab.tabIndex);
  }

  /// Navigate to home tab
  void goToHome() => setTab(NavigationTab.home.tabIndex);

  /// Navigate to chat tab
  void goToChat() => setTab(NavigationTab.chat.tabIndex);

  /// Navigate to tasks tab
  void goToTasks() => setTab(NavigationTab.tasks.tabIndex);

  /// Navigate to diet tab
  void goToDiet() => setTab(NavigationTab.diet.tabIndex);

  /// Navigate to notes tab
  void goToNotes() => setTab(NavigationTab.notes.tabIndex);
}

/// Navigation provider
final navigationProvider =
    StateNotifierProvider<NavigationNotifier, NavigationState>((ref) {
  return NavigationNotifier();
});

/// Convenience provider for current tab index
final currentTabIndexProvider = Provider<int>((ref) {
  return ref.watch(navigationProvider).currentIndex;
});
