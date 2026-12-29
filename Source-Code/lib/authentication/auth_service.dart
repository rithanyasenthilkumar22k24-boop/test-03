import 'package:firebase_auth/firebase_auth.dart';

import '../firebase/firebase_config.dart';
import '../models/user_model.dart';

/// Exception thrown when an authentication operation fails.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Handles user authentication and session state with Firebase Authentication
/// and an offline/local fallback when Firebase is not configured.
class AuthService {
  UserModel? _currentUser;
  final Map<String, UserModel> _localUsers = {};

  UserModel? get currentUser => _currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (FirebaseConfig.isInitialized) {
      try {
        final credential =
            await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final fbUser = credential.user;
        _currentUser = UserModel(
          id: fbUser?.uid ?? 'firebase-user',
          name: fbUser?.displayName?.isNotEmpty == true
              ? fbUser!.displayName!
              : normalizedEmail.split('@').first,
          email: fbUser?.email ?? normalizedEmail,
          isAdmin: normalizedEmail.contains('admin'),
        );
        return _currentUser!;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e));
      }
    }

    final existing = _localUsers[normalizedEmail];
    _currentUser = existing ??
        UserModel(
          id: 'local-user',
          name: normalizedEmail.split('@').first,
          email: normalizedEmail,
          isAdmin: normalizedEmail.contains('admin'),
        );
    return _currentUser!;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();

    if (FirebaseConfig.isInitialized) {
      try {
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        await credential.user?.updateDisplayName(trimmedName);
        _currentUser = UserModel(
          id: credential.user?.uid ?? 'firebase-user',
          name: trimmedName,
          email: normalizedEmail,
          phone: trimmedPhone,
          isAdmin: normalizedEmail.contains('admin'),
        );
        return _currentUser!;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e));
      }
    }

    if (_localUsers.containsKey(normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final user = UserModel(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      email: normalizedEmail,
      phone: trimmedPhone,
      isAdmin: normalizedEmail.contains('admin'),
    );
    _localUsers[normalizedEmail] = user;
    _currentUser = user;
    return user;
  }

  Future<void> signOut() async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseAuth.instance.signOut();
    }
    _currentUser = null;
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
