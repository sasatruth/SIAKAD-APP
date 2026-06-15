import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<String> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data()?['role'] ?? 'mahasiswa';
  }

  Future<String> getUserRoleByEmail(String email) async {
    final doc = await _db.collection('users').doc(email).get();

    if (!doc.exists) {
      return 'mahasiswa';
    }

    return doc.data()?['role'] ?? 'mahasiswa';
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}