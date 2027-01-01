
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register a new student
  Future<UserCredential> registerStudent({
    required String name,
    required String email,
    required String password,
    required String matricNumber,
    required String university,
    required String faculty,
    required String programme,
  }) async {
    UserCredential credential =
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    String userId = credential.user!.uid;

    await _firestore.collection('Users').doc(userId).set({
      'userId': userId,
      'name': name.trim(),
      'email': email.trim(),
      'matricNumber': matricNumber.trim(),
      'university': university.trim(),
      'faculty': faculty.trim(),
      'programme': programme.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  // Login student
  Future<UserCredential> loginStudent({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Get currently logged-in student
  User? get currentUser => _auth.currentUser;
}
