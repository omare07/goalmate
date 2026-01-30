import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart'; // Assuming auth provider exists
import '../models/task_model.dart';

final taskServiceProvider = Provider<TaskService>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1', 
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
  ));
  
  // Interceptor to add token
  final token = ref.watch(authProvider).token;
  if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';  
  }
  
  return TaskService(dio);
});

class TaskService {
  final Dio _dio;

  TaskService(this._dio);

  Future<List<Task>> getTasks({
    String? status,
    String? priority,
    bool? isTimeSensitive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (priority != null) queryParams['priority'] = priority;
      if (isTimeSensitive != null) queryParams['isTimeSensitive'] = isTimeSensitive;

      final response = await _dio.get('/tasks', queryParameters: queryParams);
      
      final List<dynamic> data = response.data['data'];
      return data.map((json) => Task.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load tasks: $e');
    }
  }

  Future<Task> createTask(Map<String, dynamic> taskData) async {
    try {
      final response = await _dio.post('/tasks', data: taskData);
      return Task.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  Future<Task> updateTask(String id, Map<String, dynamic> updates) async {
    try {
      final response = await _dio.patch('/tasks/$id', data: updates);
      return Task.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _dio.delete('/tasks/$id');
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }
  
  Future<void> toggleTaskStatus(String id, bool isCompleted) async {
      await updateTask(id, {
          'status': isCompleted ? 'completed' : 'pending',
          if (!isCompleted) 'completedAt': null, 
      });
  }
}
