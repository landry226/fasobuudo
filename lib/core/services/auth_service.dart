import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserModel> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _getUserProfile(credential.user!.uid);
  }

  Future<UserModel> register({
    required UserModel userModel,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: userModel.email,
      password: password,
    );
    final uid = credential.user!.uid;
    final user = userModel.copyWith(id: uid);
    await _firestore.collection('users').doc(uid).set(user.toMap());
    return user;
  }

  Future<UserModel> _getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) throw Exception('Profil utilisateur introuvable');
    final data = Map<String, dynamic>.from(doc.data()!);
    data['id'] = uid;
    return UserModel.fromMap(data);
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await _getUserProfile(user.uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
