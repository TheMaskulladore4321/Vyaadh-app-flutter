import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';

class TaskController extends ChangeNotifier {
  TaskController._();
  static final TaskController instance = TaskController._();

  final TaskService _service = TaskService();

  List<Task> _tasks = [];
  List<Task> _availableTasks = [];

  bool _isLoadingMyTasks = false;
  bool _isLoadingAvailableTasks = false;
  String? _myTasksError;
  String? _availableTasksError;

  Future<void>? _myTasksRequest;
  Future<void>? _availableTasksRequest;

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Task> get availableTasks => List.unmodifiable(_availableTasks);

  bool get isLoadingMyTasks => _isLoadingMyTasks;
  bool get isLoadingAvailableTasks => _isLoadingAvailableTasks;
  String? get myTasksError => _myTasksError;
  String? get availableTasksError => _availableTasksError;
  String? get error => _myTasksError ?? _availableTasksError;
  // Kept for compatibility with the existing screens. The authenticated
  // identity comes from AuthService, not the supplied legacy demo ID.
  List<Task> tasksForClient(String ignoredId) =>
      _tasks.where((task) => task.clientId == AuthService.instance.userId).toList();

  List<Task> tasksForWorker(String ignoredId) =>
      _tasks.where((task) => task.workerId == AuthService.instance.userId).toList();

  Future<void> loadTasksForClient(String ignoredId) => refreshMyTasks();
  Future<void> loadTasksForWorker(String ignoredId) => refreshMyTasks();

  Future<void> refreshMyTasks() {
    if (_myTasksRequest != null) return _myTasksRequest!;

    late final Future<void> request;
    request = _fetchMyTasks().whenComplete(() {
      if (identical(_myTasksRequest, request)) _myTasksRequest = null;
    });
    _myTasksRequest = request;
    return request;
  }

  Future<void> _fetchMyTasks() async {
    _isLoadingMyTasks = true;
    _myTasksError = null;
    notifyListeners();

    try {
      _tasks = await _service.getMyTasks();
    } catch (e) {
      _myTasksError = _message(e);
    } finally {
      _isLoadingMyTasks = false;
      notifyListeners();
    }
  }

  Future<void> loadAvailableTasks(String ignoredId) => refreshAvailableTasks();

  Future<void> refreshAvailableTasks() {
    if (_availableTasksRequest != null) return _availableTasksRequest!;

    late final Future<void> request;
    request = _fetchAvailableTasks().whenComplete(() {
      if (identical(_availableTasksRequest, request)) {
        _availableTasksRequest = null;
      }
    });
    _availableTasksRequest = request;
    return request;
  }

  Future<void> _fetchAvailableTasks() async {
    _isLoadingAvailableTasks = true;
    _availableTasksError = null;
    notifyListeners();

    try {
      _availableTasks = await _service.getAvailableTasks();
    } catch (e) {
      _availableTasksError = _message(e);
    } finally {
      _isLoadingAvailableTasks = false;
      notifyListeners();
    }
  }

  Future<Task?> createTask({
    required String clientId,
    required DateTime dateTime,
    required String location,
    required String description,
    required String profession,
    required Duration duration,
  }) async {
    try {
      final task = await _service.createTask(
        dateTime: dateTime,
        duration: duration,
        location: location,
        description: description,
        profession: profession,
      );
      _tasks = [..._tasks.where((t) => t.taskId != task.taskId), task];
      _myTasksError = null;
      notifyListeners();
      return task;
    } catch (e) {
      _myTasksError = _message(e);
      notifyListeners();
      return null;
    }
  }

  Future<bool> acceptTask(String taskId, String workerId) async {
    try {
      final updatedTask = await _service.acceptTask(taskId);
      _availableTasks.removeWhere((task) => task.taskId == taskId);
      _upsertMyTask(updatedTask);
      _myTasksError = null;
      _availableTasksError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _availableTasksError = _message(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeTask(String taskId, String workerId) async {
    try {
      final updatedTask = await _service.completeTask(taskId);
      _upsertMyTask(updatedTask);
      _myTasksError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _myTasksError = _message(e);
      notifyListeners();
      return false;
    }
  }

  void _upsertMyTask(Task task) {
    final index = _tasks.indexWhere((t) => t.taskId == task.taskId);
    if (index == -1) {
      _tasks = [..._tasks, task];
    } else {
      _tasks[index] = task;
    }
  }

  void clear() {
    _tasks = [];
    _availableTasks = [];
    _myTasksError = null;
    _availableTasksError = null;
    _isLoadingMyTasks = false;
    _isLoadingAvailableTasks = false;
    notifyListeners();
  }

  String _message(Object error) {
    try {
      final dynamic e = error;
      final data = e.response?.data;
      if (data is Map && data['error'] is String) {
        return data['error'] as String;
      }
    } catch (_) {}
    return 'Something went wrong. Please check your connection and try again.';
  }
}
