import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ===========================
// 📦 Import các màn hình
// ===========================
import '../presentation/login/login_page.dart';
import '../presentation/home/home_page.dart';
import '../presentation/admin/admin_master_page.dart';
import '../presentation/admin/admin_dashboard_page.dart';
import '../presentation/admin/admin_users_page.dart';
import '../presentation/admin/admin_product_page.dart';

class AppRouter {
  // ===========================
  // 🎯 Định nghĩa routes
  // ===========================
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      // 🏁 Màn hình đăng nhập
      GoRoute(
        path: '/',
        builder: (_, __) => const LoginPage(),
      ),

      // 👨‍🍳 Màn hình nghiệp vụ Staff
      GoRoute(
        path: '/home',
        builder: (_, __) =>  HomePage(),
      ),

      // 👑 Màn hình Admin tổng hợp
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminMasterPage(), // ✅ sửa điểm này
        routes: [
          GoRoute(
            path: 'dashboard',
            builder: (_, __) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: 'users',
            builder: (_, __) => const AdminUsersPage(),
          ),
          GoRoute(
            path: 'products',
            builder: (_, __) => const AdminProductPage(),
          ),
        ],
      ),
    ],
  );

  // ===========================
  // 🚪 Helper chuyển trang
  // ===========================
  static void goLogin(BuildContext context) => context.go('/');
  static void goHome(BuildContext context) => context.go('/home');
  static void goAdmin(BuildContext context) => context.go('/admin'); // ✅ trỏ vào Master
}
