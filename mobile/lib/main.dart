import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'router/app_router.dart';
import 'core/network/api_client.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'bloc/cart/cart_cubit.dart';

// ===========================
// 🔐 AuthStore (giữ JWT Token & profile toàn cục)
// ===========================
class AuthStore extends Cubit<String?> {
  AuthStore() : super(null);

  String? roleName; // 'Admin' | 'Staff'
  String? fullName;

  void setToken(String? token) {
    ApiClient.instance.setToken(token);
    emit(token);
  }

  void setProfile({String? role, String? name}) {
    roleName = role;
    fullName = name;
  }

  bool get isAdmin => roleName?.toLowerCase() == 'admin';

  void logout(BuildContext context) {
    ApiClient.instance.setToken(null);
    roleName = null;
    fullName = null;
    emit(null);
    AppRouter.goLogin(context);
  }
}

// ===========================
// 🚀 Entry point
// ===========================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.instance.init(); // ✅ Khởi tạo Dio + baseURL
  runApp(const CafeShopApp());
}

// ===========================
// 🌟 Ứng dụng chính
// ===========================
class CafeShopApp extends StatelessWidget {
  const CafeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthStore()),
        BlocProvider(create: (_) => CartCubit()),
      ],
      child: MaterialApp.router(
        title: 'Cafe POS',
        theme: AppTheme.fabi(),
        routerConfig: AppRouter.router,
        builder: EasyLoading.init(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
