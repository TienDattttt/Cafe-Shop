import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';

class AuthStore extends Cubit<String?> {
  AuthStore() : super(null) {
    // Khi ApiClient báo 401 → emit null và về login
    ApiClient.instance.onUnauthorized = () {
      emit(null);
      _routerGoLogin?.call();
    };
  }

  // Inject nhẹ 1 callback để điều hướng khi unauthorized
  void Function()? _routerGoLogin;

  void attachRouter(BuildContext context) {
    _routerGoLogin = () {
      if (context.mounted) context.go('/');
    };
  }

  void setToken(String? token) {
    ApiClient.instance.setToken(token);
    emit(token);
  }

  void logout(BuildContext context) {
    ApiClient.instance.clearToken();
    emit(null);
    if (context.mounted) context.go('/'); // quay về login
  }
}
