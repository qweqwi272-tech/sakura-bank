import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  String? get userId => _auth.currentUser?.uid;
  String? get userEmail => _auth.currentUser?.email;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> register(
    String email,
    String password,
    String name, {
    String role = 'user',
    String? category,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      // Получаем следующий числовой ID
      final counterDoc = await _db.collection('meta').doc('counter').get();
      int nextId = 1;
      if (counterDoc.exists) {
        nextId = (counterDoc.data()?['lastUserId'] as int? ?? 0) + 1;
      }
      await _db.collection('meta').doc('counter').set({'lastUserId': nextId});

      final userData = <String, dynamic>{
        'name': name,
        'email': email,
        'balance': 10000.0,
        'createdAt': FieldValue.serverTimestamp(),
        'role': role,
        'userId': nextId,
      };

      if (role == 'merchant' && category != null) {
        userData['category'] = category;
      }

      await _db.collection('users').doc(cred.user!.uid).set(userData);

      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }
}