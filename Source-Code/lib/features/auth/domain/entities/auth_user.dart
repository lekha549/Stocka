/// Lightweight domain entity representing the signed-in Stocka user session.
class AuthUser {
  const AuthUser({
    required this.email,
    required this.displayName,
    this.phone = '',
  });

  final String email;
  final String displayName;
  final String phone;
}
