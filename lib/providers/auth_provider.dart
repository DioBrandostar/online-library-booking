import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Holds auth state for the whole app (used by Provider).
/// Member B can read `user?.uid` from here to attach reservations to a user.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service}) : _service = service ?? AuthService() {
    _sub = _service.authStateChanges.listen(_onAuthChanged);
  }

  final AuthService _service;
  StreamSubscription<User?>? _sub;

  AuthStatus status = AuthStatus.unknown;
  User? user;
  Map<String, dynamic>? profile;
  bool isLoading = false;
  String? errorMessage;

  String get uid => user?.uid ?? '';
  String get displayName =>
      (profile?['name'] as String?)?.trim().isNotEmpty == true
          ? profile!['name'] as String
          : (user?.displayName ?? '');
  String get email => user?.email ?? (profile?['email'] as String? ?? '');

  Future<void> _onAuthChanged(User? u) async {
    user = u;
    if (u == null) {
      profile = null;
      status = AuthStatus.unauthenticated;
    } else {
      status = AuthStatus.authenticated;
      notifyListeners();
      try {
        profile = await _service.ensureProfile(u);
      } catch (_) {
        profile = null; // handle missing data gracefully
      }
    }
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      errorMessage = AuthService.errorMessage(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String password) =>
      _run(() => _service.register(name: name, email: email, password: password));

  Future<bool> login(String email, String password) =>
      _run(() => _service.login(email: email, password: password));

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<bool> updateName(String name) => _run(() async {
        await _service.updateName(uid, name);
        profile = {...?profile, 'name': name.trim()};
      });

  Future<void> logout() => _service.logout();

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
