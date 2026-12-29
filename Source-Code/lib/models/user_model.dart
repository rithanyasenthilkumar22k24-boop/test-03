/// Represents an authenticated user or administrator.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.isAdmin = false,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isAdmin;
}
