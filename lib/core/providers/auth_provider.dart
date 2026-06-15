import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  late final NotificationService _notificationService =
      NotificationService(_firestoreService);

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  AuthProvider() {
    // Écoute les changements d'état d'authentification Firebase en continu.
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        notifyListeners();
      } else if (_currentUser == null || _currentUser!.id != firebaseUser.uid) {
        _currentUser = await _authService.getCurrentUserProfile();
        notifyListeners();
      }
    });
  }

  /// Récupère le profil de l'utilisateur actuellement connecté.
  /// Conservé pour compatibilité avec SplashScreen.
  Future<void> checkAuth() async {
    final firebaseUser = _authService.currentFirebaseUser;
    if (firebaseUser != null && _currentUser == null) {
      _currentUser = await _authService.getCurrentUserProfile();
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentUser = await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      // Initialisation des notifications FCM en arrière-plan
      _notificationService.initialize(_currentUser!.id);
      return true;
    } catch (e) {
      _error = _parseFirebaseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String matricule,
    required UserRole role,
    String? juridictionId,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final userModel = UserModel(
        id: '',
        nom: nom.toUpperCase(),
        prenom: prenom,
        email: email,
        telephone: telephone,
        matricule: matricule,
        role: role,
        juridictionId: juridictionId,
        createdAt: DateTime.now(),
      );
      _currentUser = await _authService.register(
        userModel: userModel,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseFirebaseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String nom,
    required String prenom,
    required String telephone,
  }) async {
    if (_currentUser == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _firestoreService.updateUserProfile(
        _currentUser!.id,
        nom: nom.toUpperCase(),
        prenom: prenom,
        telephone: telephone,
      );
      _currentUser = _currentUser!.copyWith(
        nom: nom.toUpperCase(),
        prenom: prenom,
        telephone: telephone,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseFirebaseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authService.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseFirebaseError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _parseFirebaseError(String raw) {
    if (raw.contains('user-not-found')) return 'Aucun compte trouvé avec cet email';
    if (raw.contains('wrong-password') || raw.contains('invalid-credential')) {
      return 'Email ou mot de passe incorrect';
    }
    if (raw.contains('email-already-in-use')) return 'Cet email est déjà utilisé';
    if (raw.contains('weak-password')) {
      return 'Le mot de passe est trop faible (6 caractères minimum)';
    }
    if (raw.contains('invalid-email')) return "Format d'email invalide";
    if (raw.contains('network-request-failed')) {
      return 'Erreur réseau. Vérifiez votre connexion.';
    }
    if (raw.contains('too-many-requests')) return 'Trop de tentatives. Réessayez plus tard.';
    return raw.replaceAll('Exception: ', '');
  }
}
