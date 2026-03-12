import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {

  // ── Propriétés privées
  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _statusFilter;   //
  String? _priorityFilter; // "low", "medium", "high" ou null

  // ── Getters
  List<Task> get tasks {
    List<Task> result = List.of(_tasks);

    if (_statusFilter != null) {
      result = result.where((t) => t.status == _statusFilter).toList();
    }
    if (_priorityFilter != null) {
      result = result.where((t) => t.priority == _priorityFilter).toList();
    }

    result.sort((a, b) {
      final statusDiff = _statusOrder(a.status) - _statusOrder(b.status);
      if (statusDiff != 0) return statusDiff;
      return _priorityOrder(a.priority) - _priorityOrder(b.priority);
    });

    return result;
  }

  bool get isLoading         => _isLoading;
  String? get statusFilter   => _statusFilter;
  String? get priorityFilter => _priorityFilter;
  int get taskCount          => _tasks.length;

  // Compter les tâches par statut
  int countByStatus(String status) =>
      _tasks.where((t) => t.status == status).length;

  // ── Ordre de tri
  int _statusOrder(String status) {
    switch (status) {
      case 'in_progress': return 0;
      case 'todo':        return 1;
      case 'done':        return 2;
      default:            return 3;
    }
  }

  int _priorityOrder(String priority) {
    switch (priority) {
      case 'high':   return 0;
      case 'medium': return 1;
      case 'low':    return 2;
      default:       return 3;
    }
  }

  // ── CRUD

  /// Charger les tâches d'un projet
  Future<void> loadTasks(String projectId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = StorageService.instance.getTasksByProject(projectId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Créer une nouvelle tâche
  Future<void> createTask({
    required String projectId,
    required String title,
    required String description,
    String status   = 'todo',
    String priority = 'low',
    DateTime? dueDate,
  }) async {
    final task = Task(
      id:          const Uuid().v4(),
      projectId:   projectId,
      title:       title,
      description: description,
      status:      status,
      priority:    priority,
      dueDate:     dueDate,
    );

    await StorageService.instance.saveTask(task);
    _tasks.insert(0, task);
    notifyListeners();
  }

  /// Modifier une tâche existante
  Future<void> updateTask(Task task) async {
    await StorageService.instance.saveTask(task);

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  /// Changer uniquement le statut d'une tâche
  Future<void> updateStatus(String taskId, String newStatus) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index < 0) return;

    final updated = _tasks[index].copyWith(status: newStatus);
    await StorageService.instance.saveTask(updated);
    _tasks[index] = updated;
    notifyListeners();
  }

  /// Supprimer une tâche
  Future<void> deleteTask(String taskId) async {
    await StorageService.instance.deleteTask(taskId);
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  // ── Filtres
  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setPriorityFilter(String? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter   = null;
    _priorityFilter = null;
    notifyListeners();
  }

  /// Vider la liste (quand on se déconnecte)
  void clear() {
    _tasks          = [];
    _statusFilter   = null;
    _priorityFilter = null;
    notifyListeners();
  }
}
