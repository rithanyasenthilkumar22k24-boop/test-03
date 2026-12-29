import '../models/user_model.dart';

/// Handles user authentication and session state.
class AuthService {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    _currentUser = UserModel(
      id: 'local-user',
      name: email.split('@').first,
      email: email,
      isAdmin: email.toLowerCase().contains('admin'),
    );
    return _currentUser!;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _currentUser = UserModel(
      id: 'local-user',
      name: name,
      email: email,
    );
    return _currentUser!;
  }

  Future<void> signOut() async {
    _currentUser = null;
  }
}
