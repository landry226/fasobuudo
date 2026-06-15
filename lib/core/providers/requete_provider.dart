import 'dart:async';
import 'package:flutter/material.dart';
import '../models/requete_model.dart';
import '../services/firestore_service.dart';

class RequeteProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<RequeteModel> _requetes = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<RequeteModel>>? _subscription;

  List<RequeteModel> get requetes => _requetes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<RequeteModel> get requetesEnAttente =>
      _requetes.where((r) => r.statut == RequeteStatut.enAttente).toList();

  List<RequeteModel> get requetesAvecAudience =>
      _requetes.where((r) => r.statut == RequeteStatut.audienceProgrammee).toList();

  // ─── Abonnements temps réel ───────────────────────────────────────────────

  void chargerRequetesAvocat(String avocatId) {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _firestoreService.requetesAvocatStream(avocatId).listen(
      (list) {
        _requetes = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void chargerRequetesJuridiction(String juridictionId) {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription =
        _firestoreService.requetesJuridictionStream(juridictionId).listen(
      (list) {
        _requetes = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void chargerToutesRequetes() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _firestoreService.toutesRequetesStream().listen(
      (list) {
        _requetes = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void annulerEcoute() {
    _subscription?.cancel();
    _subscription = null;
  }

  // ─── Opérations CRUD ─────────────────────────────────────────────────────

  Future<bool> soumettreRequete(RequeteModel requete) async {
    _error = null;
    try {
      await _firestoreService.creerRequete(requete);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> annulerRequete(String id) async {
    try {
      await _firestoreService.supprimerRequete(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> mettreEnCours(String id) async {
    return _updateStatut(id, RequeteStatut.enCours);
  }

  Future<bool> cloturerRequete(String id) async {
    return _updateStatut(id, RequeteStatut.cloturee);
  }

  Future<bool> validerRequete(String id, String observations) async {
    return _updateStatut(id, RequeteStatut.approuvee, observations: observations);
  }

  Future<bool> rejeterRequete(String id, String motif) async {
    return _updateStatut(id, RequeteStatut.rejetee, motifRejet: motif);
  }

  Future<bool> programmerAudience(
      String id, DateTime dateAudience, String salle,
      {String? notes}) async {
    final requete = _findById(id);
    if (requete == null) return false;
    final updated = requete.copyWith(
      statut: RequeteStatut.audienceProgrammee,
      dateAudience: dateAudience,
      salleAudience: salle,
      observations: notes,
    );
    return _save(updated);
  }

  Future<bool> _updateStatut(
    String id,
    RequeteStatut statut, {
    String? motifRejet,
    String? observations,
  }) async {
    final requete = _findById(id);
    if (requete == null) return false;
    final updated = requete.copyWith(
      statut: statut,
      motifRejet: motifRejet,
      observations: observations,
    );
    return _save(updated);
  }

  Future<bool> _save(RequeteModel updated) async {
    try {
      await _firestoreService.updateRequete(updated);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  RequeteModel? _findById(String id) {
    try {
      return _requetes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Statistiques ─────────────────────────────────────────────────────────

  Map<String, int> get stats {
    return {
      'total': _requetes.length,
      'enAttente':
          _requetes.where((r) => r.statut == RequeteStatut.enAttente).length,
      'enCours':
          _requetes.where((r) => r.statut == RequeteStatut.enCours).length,
      'approuvees':
          _requetes.where((r) => r.statut == RequeteStatut.approuvee).length,
      'rejetees':
          _requetes.where((r) => r.statut == RequeteStatut.rejetee).length,
      'audiences': _requetes
          .where((r) => r.statut == RequeteStatut.audienceProgrammee)
          .length,
      'cloturees':
          _requetes.where((r) => r.statut == RequeteStatut.cloturee).length,
    };
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
