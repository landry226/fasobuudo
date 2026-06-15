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

  /// Initialise les juridictions par défaut si la collection Firestore est vide.
  Future<void> initJuridictions(List<JuridictionModel> defaultList) async {
    final snap = await _db.collection('juridictions').limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final j in defaultList) {
      batch.set(_db.collection('juridictions').doc(j.id), j.toMap());
    }
    await batch.commit();
  }

  // ─── Requêtes ─────────────────────────────────────────────────────────────

  Stream<List<RequeteModel>> requetesAvocatStream(String avocatId) {
    return _db
        .collection('requetes')
        .where('avocatId', isEqualTo: avocatId)
        .orderBy('dateDepot', descending: true)
        .snapshots()
        .map(_docsToRequetes);
  }

  Stream<List<RequeteModel>> requetesJuridictionStream(String juridictionId) {
    return _db
        .collection('requetes')
        .where('juridictionId', isEqualTo: juridictionId)
        .orderBy('dateDepot', descending: true)
        .snapshots()
        .map(_docsToRequetes);
  }

  Stream<List<RequeteModel>> toutesRequetesStream() {
    return _db
        .collection('requetes')
        .orderBy('dateDepot', descending: true)
        .snapshots()
        .map(_docsToRequetes);
  }

  List<RequeteModel> _docsToRequetes(QuerySnapshot snap) {
    return snap.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data() as Map);
      data['id'] = doc.id;
      return RequeteModel.fromMap(data);
    }).toList();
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
