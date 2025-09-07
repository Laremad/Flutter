import 'package:dio/dio.dart';
import 'package:mobile_app/models/task.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000',
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  // Get Tasks : READ
  Future<List<TaskModel>> getTask() async {
    try {
      final response = await _dio.get('/todo/tasks/'); 
      return (response.data as List)
          .map((task) => TaskModel.fromJson(task))
          .toList();
    } catch (e) {
      print(">>> Error (getTask): $e");
      return [];
    }
  }

  // Add a new Task : CREATE
  Future<void> addTask(TaskModel task) async {
    try {
      await _dio.post('/todo/tasks/', data: task.toJson()); 
    } catch (e) {
      print(">>> Error (addTask): $e");
    }
  }

  // Update a Task : UPDATE
  Future<void> updateTask(TaskModel task) async {
    try {
      await _dio.put('/todo/tasks/${task.id}/', data: task.toJson());
    } catch (e) {
      print(">>> Error (updateTask): $e");
    }
  }

  // Delete a Task : DELETE
  Future<void> deleteTask(TaskModel task) async {
    try {
      await _dio.delete('/todo/tasks/${task.id}/');
    } catch (e) {
      print(">>> Error (deleteTask): $e");
    }
  }
}
