import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunu_task/models/task.dart';

class TaskService {
  // Singleton
  TaskService._privateConstructor();
  static final TaskService instance = TaskService._privateConstructor();

  static const String _storageKey = "tasks";

  List<Task> _tasks = [];

  List<Task> getAllTasks() => _tasks;

  /// === INIT ===
  /// Charge les tâches depuis SharedPreferences
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _tasks = decoded.map((e) => Task.fromMap(e)).toList();
    }
  }

  /// Sauvegarde les tâches
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_tasks.map((e) => e.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  /// Ajouter une tâche
  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveToStorage();
  }

  /// Modifier une tâche
  Future<void> updateTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      await _saveToStorage();
    }
  }

  // Supprimer une tâche
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveToStorage();
  }

  // Récupérer les tâches d’un projet
  List<Task> getTasksByProject(String projectId) {
    return _tasks.where((t) => t.projectId == projectId).toList();
  }
}