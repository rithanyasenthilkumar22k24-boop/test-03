import 'package:material_ui/material_ui.dart';

import '../authentication/auth_service.dart';
import '../models/user_model.dart';

/// State holder for authentication status, session restore, and password reset.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  UserModel? get currentUser => _authService.currentUser;
  bool get isSignedIn => currentUser != null;
  bool get isAdmin => currentUser?.isAdmin ?? false;

  Future<void> restoreSession() async {
    await _authService.restoreSession();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    await _authService.signIn(email: email, password: password);
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _authService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    notifyListeners();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> updateProfile(UserModel updated) async {
    await _authService.updateProfile(updated);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    notifyListeners();
  }
}
