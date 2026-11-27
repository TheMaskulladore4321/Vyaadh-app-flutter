import 'package:dio/dio.dart';

import '../models/task.dart';
import 'api_client.dart';

class TaskService {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<Task>> getAvailableTasks() async {
    final response = await _dio.get('/tasks');
    return (response.data as List).map((json) => Task.fromJson(json)).toList();
  }

  Future<List<Task>> getMyTasks() async {
    final response = await _dio.get('/tasks/mine');
    return (response.data as List).map((json) => Task.fromJson(json)).toList();
  }

  Future<Task> getTask(String taskId) async {
    final response = await _dio.get('/tasks/$taskId');
    return Task.fromJson(response.data);
  }

  Future<Task> createTask({
    required DateTime dateTime,
    required Duration duration,
    required String location,
    required String description,
    required String profession,
  }) async {
    final response = await _dio.post('/tasks', data: {
      'dateTime': dateTime.toIso8601String(),
      'durationHours': duration.inMicroseconds / Duration.microsecondsPerHour,
      'location': location,
      'description': description,
      'profession': profession,
    });
    return Task.fromJson(response.data);
  }

  Future<Task> acceptTask(String taskId) async {
    final response = await _dio.patch('/tasks/$taskId/accept');
    return Task.fromJson(response.data);
  }

  Future<Task> completeTask(String taskId) async {
    final response = await _dio.patch('/tasks/$taskId/complete');
    return Task.fromJson(response.data);
  }
}
