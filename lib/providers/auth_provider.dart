import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  // ── Propriétés privées
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // ── Getters publics
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Initialisation
  /// Charge l'utilisateur connecté depuis le stockage
  Future<void> init() async {
    _currentUser =  StorageService.instance.getCurrentUser();
    notifyListeners();
  }

  // ── Connexion
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final users =  StorageService.instance.getUsers(); // await si async
      User? user;

      // Utilisation de firstWhere avec orElse pour null safety
      try {
        user = users.firstWhere(
              (u) => u.email == email.trim() && u.password == password,
        );
      } catch (_) {
        user = null;
      }

      if (user != null) {
        _currentUser = user;
        await StorageService.instance.saveCurrentUser(user);
        return true;
      } else {
        _error = 'Email ou mot de passe incorrect';
        return false;
      }
    } catch (e) {
      _error = 'Une erreur est survenue';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Inscription
  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final users =  StorageService.instance.getUsers();

      // Vérifier si l'email existe déjà
      final exists = users.any((u) => u.email == email.trim());
      if (exists) {
        _error = 'Un compte existe déjà avec cet email';
        return false;
      }

      // Créer le nouvel utilisateur
      final newUser = User(
        id: const Uuid().v4(),
        name: name.trim(),
        email: email.trim(),
        password: password,
      );

      await StorageService.instance.saveUser(newUser);
      await StorageService.instance.saveCurrentUser(newUser);
      _currentUser = newUser;
      return true;
    } catch (e) {
      _error = 'Une erreur est survenue';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Déconnexion
  Future<void> logout() async {
    await StorageService.instance.clearCurrentUser();
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  // ── Mise à jour du profil
  Future<void> updateProfile({String? name, String? email}) async {
    if (_currentUser == null) return;

    final updated = _currentUser!.copyWith(
      name: name,
      email: email,
    );

    await StorageService.instance.saveUser(updated);
    await StorageService.instance.saveCurrentUser(updated);
    _currentUser = updated;
    notifyListeners();
  }

  // ── Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}