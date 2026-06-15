import 'dart:async';
import 'package:flutter/material.dart';
import '../models/juridiction_model.dart';
import '../services/firestore_service.dart';
import '../services/data_service.dart';

class JuridictionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<JuridictionModel> _juridictions = [];
  bool _isLoading = false;
  StreamSubscription<List<JuridictionModel>>? _subscription;

  List<JuridictionModel> get juridictions => _juridictions;
  bool get isLoading => _isLoading;

  List<JuridictionModel> get actives =>
      _juridictions.where((j) => j.isActive).toList();

  List<JuridictionModel> parOrdre(OrdreJuridictionnel ordre) =>
      _juridictions.where((j) => j.ordre == ordre && j.isActive).toList();

  JuridictionModel? findById(String id) {
    try {
      return _juridictions.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> charger() async {
    _isLoading = true;
    notifyListeners();
    // Initialise les juridictions par défaut si la collection Firestore est vide.
    await _firestoreService.initJuridictions(DataService.defaultJuridictions);
    _subscription?.cancel();
    _subscription = _firestoreService.juridictionsStream().listen(
      (list) {
        _juridictions = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> ajouter(JuridictionModel j) async {
    await _firestoreService.ajouterJuridiction(j);
  }

  Future<void> supprimer(String id) async {
    await _firestoreService.supprimerJuridiction(id);
  }

  Map<OrdreJuridictionnel, int> get parOrdreStats {
    final Map<OrdreJuridictionnel, int> stats = {};
    for (final ordre in OrdreJuridictionnel.values) {
      stats[ordre] = _juridictions.where((j) => j.ordre == ordre).length;
    }
    return stats;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
