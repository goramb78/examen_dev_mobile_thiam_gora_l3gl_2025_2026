import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/project.dart';
import '../models/task.dart';

class StorageService {
  // ── Singleton
  static StorageService? _instance;
  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }
  StorageService._();

  // ── SharedPreferences
  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ── Clés de stockage
  static const String _keyOnboardingComplete = 'onboarding_complete';
  static const String _keyCurrentUser        = 'current_user';
  static const String _keyUsers              = 'users';
  static const String _keyProjects           = 'projects';
  static const String _keyTasks              = 'tasks';

  // ── Onboarding
  bool get isOnboardingComplete =>
      _prefs.getBool(_keyOnboardingComplete) ?? false;

  Future<void> setOnboardingComplete(bool value) async =>
      await _prefs.setBool(_keyOnboardingComplete, value);

  // ── Utilisateurs

  /// Récupérer tous les utilisateurs
  List<User> getUsers() {
    final raw = _prefs.getStringList(_keyUsers) ?? [];
    return raw.map((e) => User.fromMap(json.decode(e))).toList();
  }

  /// Sauvegarder un utilisateur (ajout ou mise à jour)
  Future<void> saveUser(User user) async {
    final users = getUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }
    await _prefs.setStringList(
      _keyUsers,
      users.map((u) => json.encode(u.toMap())).toList(),
    );
  }

  /// Utilisateur connecté
  User? getCurrentUser() {
    final raw = _prefs.getString(_keyCurrentUser);
    if (raw == null) return null;
    return User.fromMap(json.decode(raw));
  }

  Future<void> saveCurrentUser(User? user) async {
    if (user == null) {
      await _prefs.remove(_keyCurrentUser);
    } else {
      await _prefs.setString(_keyCurrentUser, json.encode(user.toMap()));
    }
  }

  Future<void> clearCurrentUser() async =>
      await _prefs.remove(_keyCurrentUser);

  // ── Projets

  /// Récupérer tous les projets d'un utilisateur
  List<Project> getProjectsByUser(String userId) {
    final raw = _prefs.getStringList(_keyProjects) ?? [];
    return raw
        .map((e) => Project.fromMap(json.decode(e)))
        .where((p) => p.id.startsWith(userId) || true) // tous filtrés par userId dans le provider
        .toList();
  }

  /// Récupérer tous les projets (filtrés par userId dans le provider)
  List<Project> getAllProjects() {
    final raw = _prefs.getStringList(_keyProjects) ?? [];
    return raw.map((e) => Project.fromMap(json.decode(e))).toList();
  }

  /// Sauvegarder un projet (ajout ou mise à jour)
  Future<void> saveProject(Project project) async {
    final projects = getAllProjects();
    final index = projects.indexWhere((p) => p.id == project.id);
    if (index >= 0) {
      projects[index] = project;
    } else {
      projects.add(project);
    }
    await _prefs.setStringList(
      _keyProjects,
      projects.map((p) => json.encode(p.toMap())).toList(),
    );
  }

  /// Supprimer un projet
  Future<void> deleteProject(String projectId) async {
    final projects = getAllProjects();
    projects.removeWhere((p) => p.id == projectId);
    await _prefs.setStringList(
      _keyProjects,
      projects.map((p) => json.encode(p.toMap())).toList(),
    );
  }

  // ── Tâches

  /// Récupérer toutes les tâches
  List<Task> getAllTasks() {
    final raw = _prefs.getStringList(_keyTasks) ?? [];
    return raw.map((e) => Task.fromMap(json.decode(e))).toList();
  }

  /// Récupérer les tâches d'un projet
  List<Task> getTasksByProject(String projectId) {
    return getAllTasks().where((t) => t.projectId == projectId).toList();
  }

  /// Sauvegarder une tâche (ajout ou mise à jour)
  Future<void> saveTask(Task task) async {
    final tasks = getAllTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      tasks[index] = task;
    } else {
      tasks.add(task);
    }
    await _prefs.setStringList(
      _keyTasks,
      tasks.map((t) => json.encode(t.toMap())).toList(),
    );
  }

  /// Supprimer une tâche
  Future<void> deleteTask(String taskId) async {
    final tasks = getAllTasks();
    tasks.removeWhere((t) => t.id == taskId);
    await _prefs.setStringList(
      _keyTasks,
      tasks.map((t) => json.encode(t.toMap())).toList(),
    );
  }

  /// Supprimer toutes les tâches d'un projet
  Future<void> deleteTasksByProject(String projectId) async {
    final tasks = getAllTasks();
    tasks.removeWhere((t) => t.projectId == projectId);
    await _prefs.setStringList(
      _keyTasks,
      tasks.map((t) => json.encode(t.toMap())).toList(),
    );
  }
}
