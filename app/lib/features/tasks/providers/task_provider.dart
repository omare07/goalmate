import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';
import '../../../config/app_config.dart';
import '../../../data/mock_app_data.dart';

part 'task_provider.g.dart';

@riverpod
class Tasks extends _$Tasks {
  @override
  FutureOr<List<Task>> build() async {
    // If forceMockData is enabled, return mock data immediately
    if (AppConfig.forceMockData) {
      if (AppConfig.enableLogging) {
        print('⚠️ Using mock tasks data (forceMockData enabled)');
      }
      return MockAppData.getMockTasks();
    }

    // Try to fetch from backend
    try {
      return await ref.watch(taskServiceProvider).getTasks();
    } catch (e) {
      // If in development mode and backend fails, return mock data
      if (AppConfig.isDevelopmentMode) {
        if (AppConfig.enableLogging) {
          print('⚠️ Backend unavailable, using mock tasks data');
        }
        return MockAppData.getMockTasks();
      }
      rethrow;
    }
  }

  Future<void> addTask(Task task) async {
    final service = ref.read(taskServiceProvider);
    
    // Optimistic update (optional, but skipping for now to rely on single source of truth or await)
    // Actually better to await completion and invalidate/update.
    
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.createTask(task.toJson());
      return ref.refresh(tasksProvider.future);
    });
  }

  Future<void> updateTask(Task task) async {
    final service = ref.read(taskServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.updateTask(task.id, task.toJson());
      return ref.refresh(tasksProvider.future);
    });
  }

  Future<void> deleteTask(String taskId) async {
    final service = ref.read(taskServiceProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await service.deleteTask(taskId);
      return ref.refresh(tasksProvider.future);
    });
  }

  Future<void> toggleTask(String taskId, bool isCompleted) async {
      final service = ref.read(taskServiceProvider);
      await service.toggleTaskStatus(taskId, isCompleted);
      ref.invalidateSelf();
  }
}
