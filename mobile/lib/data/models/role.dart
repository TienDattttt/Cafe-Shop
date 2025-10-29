class Role {
  final int id;
  final String name;

  Role({
    required this.id,
    required this.name,
  });

  factory Role.fromJson(Map<String, dynamic> j) => Role(
    id: j['roleId'] ?? j['role_id'] ?? j['id'] ?? 0,
    name: (j['roleName'] ?? j['role_name'] ?? j['name'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'roleName': name,
    };
    if (id != 0) map['roleId'] = id; // OK vì dynamic
    return map;
  }
}
