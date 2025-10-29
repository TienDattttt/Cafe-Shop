class AppUser {
  final int id;
  final String fullName;
  final String? email;
  final String? phone;
  final bool status;
  final int roleId;
  final String roleName;

  AppUser({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    required this.status,
    required this.roleId,
    required this.roleName,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['userId'] ?? j['user_id'] ?? j['id'] ?? 0,
    fullName: j['fullName'] ?? j['full_name'] ?? j['name'] ?? '',
    email: j['email'],
    phone: j['phone'],
    status: (j['status'] ?? 1) == 1 || j['status'] == true,
    roleId: j['roleId'] ?? j['role_id'] ?? 0,
    roleName:
    j['roleName'] ?? j['role_name'] ?? (j['role']?['roleName'] ?? ''),
  );

  Map<String, dynamic> toJson() {
    final map = {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'status': status ? 1 : 0,
      'roleId': roleId,
    };
    if (id != 0) map['userId'] = id;
    return map;
  }
}
