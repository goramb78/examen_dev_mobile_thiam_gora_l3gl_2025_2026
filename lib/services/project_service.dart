// Fichier : lib/services/project_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunu_task/models/project.dart';

class ProjectService {
  static final ProjectService instance = ProjectService._();
  ProjectService._();

  static const String _storageKey = 'projects';
  List<Project> _projects = [];

  List<Project> getProjects() => _projects;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);

    if (data != null) {
      final List decoded = json.decode(data);
      _projects = decoded.map((e) => Project.fromMap(e)).toList();
    }
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
    json.encode(_projects.map((p) => p.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addProject(Project project) async {
    _projects.add(project);
    await _saveToStorage();
  }

  Future<void> updateProject(Project project) async {
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _projects[index] = project;
      await _saveToStorage();
    }
  }

  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);
    await _saveToStorage();
  }

  Project? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearAll() async {
    _projects.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}