class UserSession {
  final String token;
  final String role; // ví dụ: 'ADMIN', 'STAFF'

  const UserSession({required this.token, required this.role});

  bool get isAdmin => role.toUpperCase() == 'ADMIN';
  bool get isStaff => role.toUpperCase() == 'STAFF';
}
