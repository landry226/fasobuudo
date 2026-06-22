import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/requete_model.dart';
import '../models/juridiction_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Juridictions ─────────────────────────────────────────────────────────

  Stream<List<JuridictionModel>> juridictionsStream() {
    return _db.collection('juridictions').snapshots().map(
          (snap) => snap.docs.map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = doc.id;
            return JuridictionModel.fromMap(data);
          }).toList(),
        );
  }

  Future<List<JuridictionModel>> getJuridictions() async {
    final snap = await _db.collection('juridictions').get();
    return snap.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = doc.id;
      return JuridictionModel.fromMap(data);
    }).toList();
  }

  Future<void> ajouterJuridiction(JuridictionModel j) async {
    await _db.collection('juridictions').doc(j.id).set(j.toMap());
  }

  Future<void> supprimerJuridiction(String id) async {
    await _db.collection('juridictions').doc(id).delete();
  }

  /// Synchronise les juridictions par défaut avec Firestore.
  /// Ajoute toute juridiction manquante (comparaison par ID).
  Future<void> initJuridictions(List<JuridictionModel> defaultList) async {
    final snap = await _db.collection('juridictions').get();
    final existingIds = snap.docs.map((d) => d.id).toSet();
    final missing = defaultList.where((j) => !existingIds.contains(j.id)).toList();
    if (missing.isEmpty) return;
    final batch = _db.batch();
    for (final j in missing) {
      batch.set(_db.collection('juridictions').doc(j.id), j.toMap());
    }
    await batch.commit();
  }

  // ─── Requêtes ─────────────────────────────────────────────────────────────

  Stream<List<RequeteModel>> requetesAvocatStream(String avocatId) {
    return _db
        .collection('requetes')
        .where('avocatId', isEqualTo: avocatId)
        .snapshots()
        .map((snap) {
          final list = _docsToRequetes(snap);
          list.sort((a, b) => b.dateDepot.compareTo(a.dateDepot));
          return list;
        });
  }

  Stream<List<RequeteModel>> requetesJuridictionStream(String juridictionId) {
    return _db
        .collection('requetes')
        .where('juridictionId', isEqualTo: juridictionId)
        .snapshots()
        .map((snap) {
          final list = _docsToRequetes(snap);
          list.sort((a, b) => b.dateDepot.compareTo(a.dateDepot));
          return list;
        });
  }

  Stream<List<RequeteModel>> toutesRequetesStream() {
    return _db
        .collection('requetes')
        .orderBy('dateDepot', descending: true)
        .snapshots()
        .map(_docsToRequetes);
  }

  List<RequeteModel> _docsToRequetes(QuerySnapshot snap) {
    final results = <RequeteModel>[];
    for (final doc in snap.docs) {
      try {
        final data = Map<String, dynamic>.from(doc.data() as Map);
        data['id'] = doc.id;
        results.add(RequeteModel.fromMap(data));
      } catch (_) {
        // Ignore les documents corrompus sans faire crasher toute la liste
      }
    }
    return results;
  }

  Future<RequeteModel> creerRequete(RequeteModel requete) async {
    await _db.collection('requetes').doc(requete.id).set(requete.toMap());
    return requete;
  }

  Future<void> updateRequete(RequeteModel requete) async {
    await _db.collection('requetes').doc(requete.id).update(requete.toMap());
  }

  // ─── Utilisateurs ─────────────────────────────────────────────────────────

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = uid;
    return UserModel.fromMap(data);
  }

  Future<void> updateUserProfile(String uid,
      {required String nom,
      required String prenom,
      required String telephone}) async {
    await _db.collection('users').doc(uid).update({
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
    });
  }

  Future<void> supprimerRequete(String id) async {
    await _db.collection('requetes').doc(id).delete();
  }

  Stream<List<UserModel>> tousUtilisateursStream() {
    return _db
        .collection('users')
        .orderBy('nom')
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final data = Map<String, dynamic>.from(doc.data());
              data['id'] = doc.id;
              return UserModel.fromMap(data);
            }).toList());
  }

  Future<void> supprimerUtilisateur(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({'fcmToken': token});
  }
}
