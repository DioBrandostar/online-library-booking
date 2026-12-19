import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Wraps Firebase Auth + the Firestore profile document (users/{uid}).
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _userDoc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  Future<User> login({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user!;
  }

  Future<void> logout() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Returns the profile map, or null if the document is missing.
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data();
  }

  /// Creates the profile document again if it was deleted / never created.
  Future<Map<String, dynamic>> ensureProfile(User user) async {
    final existing = await getProfile(user.uid);
    if (existing != null) return existing;
    final data = {
      'uid': user.uid,
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    };
    await _userDoc(user.uid).set(data);
    return (await getProfile(user.uid)) ?? data;
  }

  Future<void> updateName(String uid, String name) async {
    await _userDoc(uid).set({'name': name.trim()}, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(name.trim());
  }

  /// Converts Firebase error codes into friendly messages.
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password is too weak (min 6 characters).';
        case 'network-request-failed':
          return 'No internet connection. Please try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return error.message ?? 'Authentication error. Please try again.';
      }
    }
    if (error is FirebaseException) {
      return error.message ?? 'Database error. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
