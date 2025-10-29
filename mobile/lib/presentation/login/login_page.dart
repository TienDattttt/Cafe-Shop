import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../../data/repositories/api_repository.dart';
import '../../main.dart'; // để dùng AuthStore
import '../../router/app_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtl = TextEditingController(text: 'admin@shop.com');
  final passCtl = TextEditingController(text: '123456');
  bool loading = false;
  final repo = ApiRepository();

  @override
  void dispose() {
    emailCtl.dispose();
    passCtl.dispose();
    super.dispose();
  }

  // ===========================================
  // 🔐 Đăng nhập và điều hướng theo vai trò
  // ===========================================
  Future<void> _login() async {
    final email = emailCtl.text.trim();
    final pass = passCtl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email và mật khẩu')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      EasyLoading.show(status: 'Đang đăng nhập...');

      // 🔸 Gọi API đăng nhập (trả về token + thông tin người dùng)
      final res = await repo.login(email, pass);
      final token = res['token'];
      final role = res['role'] ?? res['roleName'] ?? '';
      final fullName = res['fullName'] ?? res['username'] ?? '';

      // 🔸 Lưu vào AuthStore toàn cục
      final auth = context.read<AuthStore>();
      auth.setToken(token);
      auth.setProfile(role: role, name: fullName);

      EasyLoading.dismiss();

      // 🔸 Điều hướng theo role
      if (auth.isAdmin) {
        AppRouter.goAdmin(context);
      } else {
        AppRouter.goHome(context);
      }
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đăng nhập thất bại: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  // ===========================================
  // 🖼️ Giao diện
  // ===========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  '☕ Cafe POS Login',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),

                // 🔸 Email
                TextField(
                  controller: emailCtl,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // 🔸 Password
                TextField(
                  controller: passCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mật khẩu',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // 🔸 Nút đăng nhập
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: loading ? null : _login,
                    icon: const Icon(Icons.login),
                    label: const Text('Đăng nhập'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
