import 'package:firebase_auth/firebase_auth.dart';

import '../firebase/firebase_config.dart';
import '../models/user_model.dart';
import '../services/user_profile_service.dart';

/// Exception thrown when an authentication operation fails.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _LocalAccount {
  const _LocalAccount({required this.user, required this.password});

  final UserModel user;
  final String password;
}

/// Handles user authentication, password reset, and session management with
/// Firebase Authentication and a local fallback when Firebase is unconfigured.
class AuthService {
  AuthService({UserProfileService? profileService})
      : _profileService = profileService ?? UserProfileService();

  final UserProfileService _profileService;
  UserModel? _currentUser;
  final Map<String, _LocalAccount> _localAccounts = {
    'demo@furryadopt.com': const _LocalAccount(
      user: UserModel(
        id: 'demo-user',
        name: 'Demo Adopter',
        email: 'demo@furryadopt.com',
        phone: '+1 555 010 1234',
        address: '123 Maple Street, Austin, TX',
      ),
      password: 'password123',
    ),
    'admin@furryadopt.com': const _LocalAccount(
      user: UserModel(
        id: 'admin-user',
        name: 'Shelter Admin',
        email: 'admin@furryadopt.com',
        phone: '+1 555 010 9999',
        isAdmin: true,
      ),
      password: 'admin123',
    ),
  };

  UserModel? get currentUser => _currentUser;

  /// Restores an active Firebase Auth session if available.
  Future<UserModel?> restoreSession() async {
    if (FirebaseConfig.isInitialized) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        final email = fbUser.email ?? '';
        final fallback = UserModel(
          id: fbUser.uid,
          name: fbUser.displayName?.isNotEmpty == true
              ? fbUser.displayName!
              : email.split('@').first,
          email: email,
        );
        _currentUser = await _profileService.fetchProfile(fallback);
      }
    }
    return _currentUser;
  }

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
        final fallback = UserModel(
          id: fbUser?.uid ?? 'firebase-user',
          name: fbUser?.displayName?.isNotEmpty == true
              ? fbUser!.displayName!
              : normalizedEmail.split('@').first,
          email: fbUser?.email ?? normalizedEmail,
        );
        _currentUser = await _profileService.fetchProfile(fallback);
        return _currentUser!;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e));
      }
    }

    final account = _localAccounts[normalizedEmail];
    if (account == null || account.password != password) {
      throw const AuthException('Invalid email or password.');
    }
    _currentUser = await _profileService.fetchProfile(account.user);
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
          isAdmin: false,
        );
        return _currentUser!;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e));
      }
    }

    if (_localAccounts.containsKey(normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final user = UserModel(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: trimmedName,
      email: normalizedEmail,
      phone: trimmedPhone,
      isAdmin: normalizedEmail.contains('admin'),
    );
    _localAccounts[normalizedEmail] =
        _LocalAccount(user: user, password: password);
    _currentUser = await _profileService.saveProfile(user);
    return _currentUser!;
  }

  Future<UserModel> updateProfile(UserModel updated) async {
    final saved = await _profileService.saveProfile(updated);
    _currentUser = saved;
    final key = saved.email.trim().toLowerCase();
    final existing = _localAccounts[key];
    if (existing != null) {
      _localAccounts[key] = _LocalAccount(
        user: saved,
        password: existing.password,
      );
    }
    return saved;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (FirebaseConfig.isInitialized) {
      try {
        await FirebaseAuth.instance
            .sendPasswordResetEmail(email: normalizedEmail);
        return;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e));
      }
    }

    if (!_localAccounts.containsKey(normalizedEmail)) {
      throw const AuthException('No account found with this email.');
    }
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
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
