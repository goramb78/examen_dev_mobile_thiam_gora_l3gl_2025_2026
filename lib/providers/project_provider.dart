import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/project.dart';
import '../services/storage_service.dart';

class ProjectProvider extends ChangeNotifier {

  // ── Propriétés privées
  List<Project> _projects = [];
  Project? _selectedProject;
  bool _isLoading = false;

  // ── Getters publics
  List<Project> get projects        => List.unmodifiable(_projects);
  Project? get selectedProject      => _selectedProject;
  bool get isLoading                => _isLoading;
  int get projectCount              => _projects.length;

  /// Récupérer un projet par son id
  Project? getById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Chargement
  Future<void> loadProjects(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final all = StorageService.instance.getAllProjects();
      // Filtrer les projets appartenant à cet utilisateur
      _projects = all.where((p) => p.userId == userId).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Créer un projet
  Future<void> createProject({
    required String userId,
    required String name,
    required String description,
    Color color = const Color(0xFF0293ED),
  }) async {
    final project = Project(
      id:          const Uuid().v4(),
      userId:      userId,
      name:        name,
      description: description,
      color:       color,
    );

    await StorageService.instance.saveProject(project);
    _projects.insert(0, project);
    notifyListeners();
  }

  // ── Modifier un projet
  Future<void> updateProject(Project project) async {
    await StorageService.instance.saveProject(project);

    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index >= 0) {
      _projects[index] = project;
      if (_selectedProject?.id == project.id) {
        _selectedProject = project;
      }
      notifyListeners();
    }
  }

  // ── Supprimer un projet
  Future<void> deleteProject(String projectId) async {
    await StorageService.instance.deleteProject(projectId);
    await StorageService.instance.deleteTasksByProject(projectId);

    _projects.removeWhere((p) => p.id == projectId);
    if (_selectedProject?.id == projectId) {
      _selectedProject = null;
    }
    notifyListeners();
  }

  // ── Sélectionner un projet
  void selectProject(Project? project) {
    _selectedProject = project;
    notifyListeners();
  }

  // ── Vider les données
  void clear() {
    _projects        = [];
    _selectedProject = null;
    notifyListeners();
  }
}
