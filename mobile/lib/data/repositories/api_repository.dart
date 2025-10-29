import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/product.dart';
import '../models/table_seat.dart';
import '../models/category.dart';
import '../models/role.dart';
import '../models/user.dart';
import '../models/topping.dart';
import '../../core/network/api_client.dart';

// ===========================
// 💾 Repository Interface
// ===========================
abstract class IRepository {
  // Auth
  Future<Map<String, dynamic>> login(String email, String password);

// Staff
  Future<List<TableSeat>> getTables();
  Future<void> updateTableStatus({required int tableId, required bool serving});

  Future<List<Category>> getCategories();
  Future<List<Product>> getProducts({int? categoryId});
  Future<List<Product>> searchProducts(String keyword);
  Future<List<Topping>> getToppings();

  Future<int> createOrder({
    int? tableId,
    required String orderType, // "EAT_IN" | "TAKE_AWAY"
    String? note,
  });

  Future<void> addOrderDetail({
    required int orderId,
    required int productId,
    required int quantity,
    required double price,
    String? note,
  });

  Future<void> addToppingToDetail({
    required int detailId,
    required int toppingId,
    required int quantity,
  });

  Future<void> payOrder({
    required int orderId,
    required double amount,
    required String paymentMethod, // "CASH" | "CARD" ...
    double? cashReceived,
    double? changeAmount,
    String? note,
  });

  // Reports
  Future<List<Map<String, dynamic>>> getRevenueReport();
  Future<List<Map<String, dynamic>>> getTopCategoryReport();
  Future<List<Map<String, dynamic>>> getOrderLogReport();

  // Admin
  Future<List<Category>> adminGetCategories();
  Future<List<Product>> adminGetProducts();
  Future<List<Topping>> adminGetToppings();
  Future<List<TableSeat>> adminGetTables();

  Future<Category> adminCreateCategory(Category c);
  Future<Category> adminUpdateCategory(Category c);
  Future<void> adminDeleteCategory(int id);

  Future<Product> adminCreateProduct(Product p);
  Future<Product> adminUpdateProduct(Product p);
  Future<void> adminDeleteProduct(int id);

  Future<Topping> adminCreateTopping(Topping t);
  Future<Topping> adminUpdateTopping(Topping t);
  Future<void> adminDeleteTopping(int id);

  Future<TableSeat> adminCreateTable(TableSeat t);
  Future<TableSeat> adminUpdateTable(TableSeat t);
  Future<void> adminDeleteTable(int id);

  Future<List<AppUser>> adminGetUsers();
  Future<List<Role>> adminGetRoles();
  Future<AppUser> adminCreateUser(AppUser u);
  Future<AppUser> adminUpdateUser(AppUser u);
  Future<void> adminToggleUserStatus(int id, bool active);
  Future<void> adminResetPassword(int id, String newPassword);
  Future<void> adminDeleteUser(int id);
}

// ===========================
// 🧠 Implementation
// ===========================
class ApiRepository implements IRepository {
  final Dio _dio = ApiClient.instance.dio;


  // ===========================
  // 🔐 Auth
  // ===========================
  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    // Trả token + role + fullName ...
    return Map<String, dynamic>.from(res.data);
  }

  // ============ MENU (Staff) ============
  Future<List<Category>> getCategories() async {
    final res = await _dio.get('/api/menu/categories');
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map((j) => Category.fromJson(j)).toList();
  }

  Future<List<Product>> getProducts({int? categoryId}) async {
    final res = await _dio.get(
      '/api/menu/products',
      queryParameters: categoryId != null && categoryId > 0
          ? {'categoryId': categoryId}
          : null,
    );
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map((j) => Product.fromJson(j)).toList();
  }

  Future<List<Topping>> getToppings() async {
    final res = await _dio.get('/api/menu/toppings');
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map((j) => Topping.fromJson(j)).toList();
  }

  // ============ Tables ============
  @override
  Future<List<TableSeat>> getTables() async {
    final res = await _dio.get('/api/menu/tables');
    final list = res.data as List;
    return list.map((e) => TableSeat.fromJson(e)).toList();
  }

  @override
  Future<void> updateTableStatus({required int tableId, required bool serving}) async {
    await _dio.put('/api/menu/tables/$tableId/status', queryParameters: {
      'status': serving,
    });
  }

  // ============ Products (search nhanh cho Staff) ============
  @override
  Future<List<Product>> searchProducts(String keyword) async {
    final res = await _dio.get(
      '/api/menu/products/search',
      queryParameters: {'keyword': keyword},
    );
    final list = res.data as List;
    return list.map((e) => Product.fromJson(e)).toList();
  }

  // ============ Orders ============
  // Backend lấy userId từ JWT => KHÔNG gửi userId ở đây
  @override
  Future<int> createOrder({
    int? tableId,
    required String orderType, // "EAT_IN" | "TAKE_AWAY"
    String? note,
  }) async {
    final body = <String, dynamic>{
      'orderType': orderType,
      if (tableId != null) 'tableId': tableId,
      if (note != null && note.isNotEmpty) 'note': note,
    };

    final res = await _dio.post('/api/orders', data: body);

    final obj = Map<String, dynamic>.from(res.data);
    final raw = obj['order_id'] ?? obj['orderId'];
    return (raw as num).toInt();
  }


  Future<void> addOrderDetail({
    required int orderId,
    required int productId,
    required int quantity,
    required double price,
    String? note,
  }) async {
    await _dio.post('/api/orders/$orderId/details', data: {
      'productId': productId,
      'quantity': quantity,
      'price': price,
      'note': note,
    });
  }

  Future<void> addToppingToDetail({
    required int detailId,
    required int toppingId,
    required int quantity,
  }) async {
    await _dio.post('/api/orders/details/$detailId/toppings', data: {
      'toppingId': toppingId,
      'quantity': quantity,
    });
  }

  Future<void> payOrder({
    required int orderId,
    required double amount,
    required String paymentMethod, // "CASH" | "CARD" ...
    double? cashReceived,
    double? changeAmount,
    String? note,
  }) async {
    await _dio.post('/api/orders/$orderId/payment', data: {
      'amount': amount,
      'paymentMethod': paymentMethod,
      'cashReceived': cashReceived,
      'changeAmount': changeAmount,
      'note': note,
    });
  }


  // ===========================
  // 📊 Reports
  // ===========================
  @override
  Future<List<Map<String, dynamic>>> getRevenueReport() async {
    final res = await _dio.get('/api/reports/revenue');
    return (res.data as List).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getTopCategoryReport() async {
    final res = await _dio.get('/api/reports/top-category');
    return (res.data as List).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getOrderLogReport() async {
    final res = await _dio.get('/api/reports/order-log');
    return (res.data as List).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // ===========================
  // 🧭 Admin Master Data
  // ===========================
  @override
  Future<List<Category>> adminGetCategories() async {
    final res = await _dio.get('/api/admin/categories');
    return (res.data as List).map((e) => Category.fromJson(e)).toList();
  }

  @override
  Future<List<Product>> adminGetProducts() async {
    final res = await _dio.get('/api/admin/products');
    return (res.data as List).map((e) => Product.fromJson(e)).toList();
  }

  @override
  Future<List<Topping>> adminGetToppings() async {
    final res = await _dio.get('/api/admin/toppings');
    return (res.data as List).map((e) => Topping.fromJson(e)).toList();
  }

  @override
  Future<List<TableSeat>> adminGetTables() async {
    final res = await _dio.get('/api/admin/tables');
    return (res.data as List).map((e) => TableSeat.fromJson(e)).toList();
  }

  // ---------- CRUD CATEGORY ----------
  @override
  Future<Category> adminCreateCategory(Category c) async {
    final res = await _dio.post('/api/admin/categories', data: c.toJson());
    return Category.fromJson(res.data);
  }

  @override
  Future<Category> adminUpdateCategory(Category c) async {
    final res = await _dio.put('/api/admin/categories/${c.id}', data: c.toJson());
    return Category.fromJson(res.data);
  }

  @override
  Future<void> adminDeleteCategory(int id) async {
    await _dio.delete('/api/admin/categories/$id');
  }

  // ---------- CRUD PRODUCT ----------
  @override
  Future<Product> adminCreateProduct(Product p) async {
    final res = await _dio.post('/api/admin/products', data: p.toJson());
    return Product.fromJson(res.data);
  }

  @override
  Future<Product> adminUpdateProduct(Product p) async {
    final res = await _dio.put('/api/admin/products/${p.id}', data: p.toJson());
    return Product.fromJson(res.data);
  }

  @override
  Future<void> adminDeleteProduct(int id) async {
    await _dio.delete('/api/admin/products/$id');
  }

  // ---------- CRUD TOPPING ----------
  @override
  Future<Topping> adminCreateTopping(Topping t) async {
    final res = await _dio.post('/api/admin/toppings', data: t.toJson());
    return Topping.fromJson(res.data);
  }

  @override
  Future<Topping> adminUpdateTopping(Topping t) async {
    final res = await _dio.put('/api/admin/toppings/${t.id}', data: t.toJson());
    return Topping.fromJson(res.data);
  }

  @override
  Future<void> adminDeleteTopping(int id) async {
    await _dio.delete('/api/admin/toppings/$id');
  }

  // ---------- CRUD TABLE ----------
  @override
  Future<TableSeat> adminCreateTable(TableSeat t) async {
    final res = await _dio.post('/api/admin/tables', data: t.toJson());
    return TableSeat.fromJson(res.data);
  }

  @override
  Future<TableSeat> adminUpdateTable(TableSeat t) async {
    final res = await _dio.put('/api/admin/tables/${t.id}', data: t.toJson());
    return TableSeat.fromJson(res.data);
  }

  @override
  Future<void> adminDeleteTable(int id) async {
    await _dio.delete('/api/admin/tables/$id');
  }

  // ===========================
  // 👥 Admin Users & Roles
  // ===========================
  @override
  Future<List<AppUser>> adminGetUsers() async {
    final res = await _dio.get('/api/users');
    return (res.data as List).map((e) => AppUser.fromJson(e)).toList();
  }

  @override
  Future<List<Role>> adminGetRoles() async {
    final res = await _dio.get('/api/roles');
    return (res.data as List).map((e) => Role.fromJson(e)).toList();
  }

  @override
  Future<AppUser> adminCreateUser(AppUser u) async {
    final res = await _dio.post('/api/users', data: u.toJson());
    return AppUser.fromJson(res.data);
  }

  @override
  Future<AppUser> adminUpdateUser(AppUser u) async {
    final res = await _dio.put('/api/users/${u.id}', data: u.toJson());
    return AppUser.fromJson(res.data);
  }

  @override
  Future<void> adminToggleUserStatus(int id, bool active) async {
    await _dio.patch('/api/users/$id/status',
        queryParameters: {'active': active});
  }

  @override
  Future<void> adminResetPassword(int id, String newPassword) async {
    await _dio.patch('/api/users/$id/reset-password',
        data: {'newPassword': newPassword});
  }

  @override
  Future<void> adminDeleteUser(int id) async {
    await _dio.delete('/api/users/$id');
  }
}
