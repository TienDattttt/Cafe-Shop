import 'package:flutter/material.dart';
import '../../data/repositories/api_repository.dart';
import '../../data/models/user.dart';
import '../../data/models/role.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final repo = ApiRepository();
  List<AppUser> users = [];
  List<Role> roles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await Future.wait([repo.adminGetUsers(), repo.adminGetRoles()]);
      users = res[0] as List<AppUser>;
      roles = res[1] as List<Role>;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi tải users/roles: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  Role? _roleById(int id) => roles.firstWhere((r) => r.id == id, orElse: () => Role(id: id, name: 'Unknown'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Nhân viên'),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createUser,
        child: const Icon(Icons.person_add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
        itemCount: users.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final u = users[i];
          return ListTile(
            leading: CircleAvatar(child: Text(u.fullName.isNotEmpty ? u.fullName[0] : '?')),
            title: Text(u.fullName),
            subtitle: Text('${u.email ?? ''} • ${_roleById(u.roleId)?.name ?? ''} • ${u.status ? 'Hoạt động' : 'Khoá'}'),
            trailing: PopupMenuButton<String>(
              onSelected: (key) async {
                if (key == 'edit') await _editUser(u);
                if (key == 'toggle') await _toggleStatus(u);
                if (key == 'reset') await _resetPassword(u);
                if (key == 'delete') await _deleteUser(u);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Sửa thông tin / Vai trò')),
                PopupMenuItem(value: 'toggle', child: Text(u.status ? 'Khoá tài khoản' : 'Mở khoá')),
                const PopupMenuItem(value: 'reset', child: Text('Reset mật khẩu')),
                const PopupMenuItem(value: 'delete', child: Text('Xoá')),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _createUser() async {
    final result = await _userDialog();
    if (result == null) return;
    final created = await repo.adminCreateUser(result);
    setState(() => users.add(created));
  }

  Future<void> _editUser(AppUser u) async {
    final updated = await _userDialog(user: u);
    if (updated == null) return;
    final res = await repo.adminUpdateUser(updated);
    final idx = users.indexWhere((x) => x.id == u.id);
    setState(() => users[idx] = res);
  }

  Future<void> _toggleStatus(AppUser u) async {
    final newStatus = !u.status;
    await repo.adminToggleUserStatus(u.id, newStatus);

    // ✅ tạo bản sao mới vì AppUser có field final
    final updated = AppUser(
      id: u.id,
      fullName: u.fullName,
      email: u.email,
      phone: u.phone,
      roleId: u.roleId,
      roleName: u.roleName,
      status: newStatus,
    );

    final idx = users.indexWhere((x) => x.id == u.id);
    if (idx != -1) {
      setState(() => users[idx] = updated);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newStatus
            ? '✅ Đã mở khoá tài khoản ${u.fullName}'
            : '🔒 Đã khoá tài khoản ${u.fullName}'),
      ),
    );
  }

  Future<void> _resetPassword(AppUser u) async {
    final pass = await _prompt('Mật khẩu mới');
    if (pass == null || pass.isEmpty) return;
    await repo.adminResetPassword(u.id, pass);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã reset mật khẩu')));
  }

  Future<void> _deleteUser(AppUser u) async {
    final ok = await _confirm('Xoá ${u.fullName}?');
    if (ok != true) return;
    await repo.adminDeleteUser(u.id);
    setState(() => users.removeWhere((x) => x.id == u.id));
  }

  Future<AppUser?> _userDialog({AppUser? user}) async {
    final nameCtl = TextEditingController(text: user?.fullName ?? '');
    final emailCtl = TextEditingController(text: user?.email ?? '');
    final phoneCtl = TextEditingController(text: user?.phone ?? '');
    int roleId = user?.roleId ?? (roles.isNotEmpty ? roles.first.id : 2);

    final result = await showDialog<AppUser>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(user == null ? 'Tạo nhân viên' : 'Sửa nhân viên'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Họ tên')),
              TextField(controller: emailCtl, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: phoneCtl, decoration: const InputDecoration(labelText: 'SĐT')),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: roleId,
                items: roles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
                onChanged: (v) => roleId = v ?? roleId,
                decoration: const InputDecoration(labelText: 'Vai trò'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final u = AppUser(
                id: user?.id ?? 0,
                fullName: nameCtl.text.trim(),
                email: emailCtl.text.trim(),
                phone: phoneCtl.text.trim(),
                status: user?.status ?? true,
                roleId: roleId,
                roleName: roles.firstWhere((r) => r.id == roleId).name,
              );
              Navigator.pop(context, u);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    return result;
  }

  Future<String?> _prompt(String title) async {
    final ctl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(context, ctl.text.trim()), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<bool?> _confirm(String msg) async {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Không')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Có')),
        ],
      ),
    );
  }
}
