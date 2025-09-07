import 'package:flutter/material.dart';
import 'package:mobile_app/services/api.dart';
import 'package:mobile_app/models/task.dart';

class TaskProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<TaskModel> _tasks = [];

  List<TaskModel> get tasks => _tasks.reversed.toList();

  Future<void> fetchTasks() async {
    _tasks = await _apiService.getTask();
    notifyListeners();
  }

  Future<void> addTask(TaskModel task) async {
    await _apiService.addTask(task);
    fetchTasks();
  }
  Future<void> updateTask(TaskModel task) async {
    await _apiService.updateTask(task);
    fetchTasks();
  }
  Future<void> deleteTask(TaskModel task) async {
    await _apiService.deleteTask(task);
    fetchTasks();
  }
}
