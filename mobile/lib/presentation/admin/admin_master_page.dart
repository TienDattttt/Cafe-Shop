import 'package:flutter/material.dart';
import '../../data/repositories/api_repository.dart';
import '../../data/models/category.dart';
import '../../data/models/product.dart';
import '../../data/models/topping.dart';
import '../../data/models/table_seat.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';

class AdminMasterPage extends StatefulWidget {
  const AdminMasterPage({super.key});

  @override
  State<AdminMasterPage> createState() => _AdminMasterPageState();
}

class _AdminMasterPageState extends State<AdminMasterPage> with SingleTickerProviderStateMixin {
  final repo = ApiRepository();
  late TabController tab;

  List<Category> cats = [];
  List<Product> prods = [];
  List<Topping> tops = [];
  List<TableSeat> tables = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    tab = TabController(length: 4, vsync: this);
    _loadAll();
  }

  Future<bool?> _confirm(String message) async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đồng ý')),
        ],
      ),
    );
  }


  Future<void> _loadAll() async {
    setState(() => loading = true);
    try {
      final res = await Future.wait([
        repo.adminGetCategories(),
        repo.adminGetProducts(),
        repo.adminGetToppings(),
        repo.adminGetTables(),
      ]);
      setState(() {
        cats   = res[0] as List<Category>;
        prods  = res[1] as List<Product>;
        tops   = res[2] as List<Topping>;
        tables = res[3] as List<TableSeat>;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi tải master: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý hệ thống'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/dashboard'),
        ),
        bottom: TabBar(
          controller: tab,
          tabs: const [
            Tab(text: 'Loại món'),
            Tab(text: 'Món'),
            Tab(text: 'Topping'),
            Tab(text: 'Bàn'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () async {
              final ok = await _confirm('Bạn có chắc muốn đăng xuất?');
              if (ok != true) return;

              // Clear token và về màn login
              ApiClient.instance.setToken(null); // hoặc .clearToken() nếu bạn đã có
              if (!mounted) return;
              context.go('/'); // quay về login
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: tab,
        children: [
          _buildCategoryTab(),
          _buildProductTab(),
          _buildToppingTab(),
          _buildTableTab(),
        ],
      ),
    );
  }

  // ---------- Category ----------
  Widget _buildCategoryTab() {
    return _crudList<Category>(
      items: cats,
      title: (c) => c.name,
      subtitle: (c) => c.description ?? '',
      onCreate: () async {
        final name = await _prompt('Tên loại món');
        if (name == null) return;
        final desc = await _prompt('Mô tả (optional)');
        final newC = Category(id: 0, name: name, description: desc);
        final created = await repo.adminCreateCategory(newC);
        setState(() => cats.add(created));
      },
      onEdit: (c) async {
        final name = await _prompt('Tên loại món', initial: c.name);
        if (name == null) return;
        final desc = await _prompt('Mô tả', initial: c.description ?? '');
        final upd = await repo.adminUpdateCategory(Category(id: c.id, name: name, description: desc));
        final idx = cats.indexWhere((x) => x.id == c.id);
        setState(() => cats[idx] = upd);
      },
      onDelete: (c) async {
        await repo.adminDeleteCategory(c.id);
        setState(() => cats.removeWhere((x) => x.id == c.id));
      },
    );
  }

  // ---------- Product ----------
// ---------- Product ----------
  Widget _buildProductTab() {
    return _crudList<Product>(
      items: prods,
      title: (p) => p.name,
      subtitle: (p) {
        final cat = cats.firstWhere(
              (c) => c.id == p.categoryId,
          orElse: () => Category(id: 0, name: 'Không rõ'),
        );
        return 'Giá: ${p.price.toStringAsFixed(0)}đ • Loại: ${cat.name}';
      },
      onCreate: () async {
        final result = await _showProductDialog();
        if (result == null) return;

        final p = await repo.adminCreateProduct(result);
        setState(() => prods.add(p));
      },
      onEdit: (p) async {
        final result = await _showProductDialog(existing: p);
        if (result == null) return;

        final upd = await repo.adminUpdateProduct(result);
        final idx = prods.indexWhere((x) => x.id == p.id);
        setState(() => prods[idx] = upd);
      },
      onDelete: (p) async {
        await repo.adminDeleteProduct(p.id);
        setState(() => prods.removeWhere((x) => x.id == p.id));
      },
    );
  }

  /// Hiển thị dialog thêm/sửa món
  Future<Product?> _showProductDialog({Product? existing}) async {
    final nameCtl = TextEditingController(text: existing?.name ?? '');
    final priceCtl = TextEditingController(
      text: existing?.price.toStringAsFixed(0) ?? '',
    );
    final imageCtl = TextEditingController(text: existing?.imageUrl ?? '');
    final descCtl = TextEditingController(text: existing?.description ?? '');

    int selectedCatId =
        existing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : 0);

    return showDialog<Product>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(existing == null ? 'Thêm món mới' : 'Chỉnh sửa món'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtl,
                  decoration: const InputDecoration(labelText: 'Tên món'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giá (đ)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: selectedCatId,
                  decoration: const InputDecoration(labelText: 'Loại món'),
                  items: cats
                      .map(
                        (c) => DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                      .toList(),
                  onChanged: (v) => selectedCatId = v ?? 0,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: imageCtl,
                  decoration: const InputDecoration(
                    labelText: 'Ảnh (URL)',
                    hintText: 'Nhập đường dẫn ảnh hoặc để trống',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả',
                    hintText: 'Nhập mô tả ngắn gọn về món',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtl.text.trim();
                final price = double.tryParse(priceCtl.text.trim()) ?? 0;
                final imageUrl = imageCtl.text.trim();
                final desc = descCtl.text.trim();

                if (name.isEmpty || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vui lòng nhập đầy đủ tên và giá món'),
                    ),
                  );
                  return;
                }

                final p = Product(
                  id: existing?.id ?? 0,
                  name: name,
                  price: price,
                  categoryId: selectedCatId,
                  imageUrl: imageUrl.isEmpty ? null : imageUrl,
                  description: desc.isEmpty ? null : desc,
                );

                Navigator.pop(ctx, p);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }



  // ---------- Topping ----------
  Widget _buildToppingTab() {
    return _crudList<Topping>(
      items: tops,
      title: (t) => t.name,
      subtitle: (t) => 'Giá: ${t.price.toStringAsFixed(0)}',
      onCreate: () async {
        final name = await _prompt('Tên topping');
        if (name == null) return;
        final priceStr = await _prompt('Giá topping');
        if (priceStr == null) return;
        final created = await repo.adminCreateTopping(
          Topping(id: 0, name: name, price: double.tryParse(priceStr) ?? 0),
        );
        setState(() => tops.add(created));
      },
      onEdit: (t) async {
        final name = await _prompt('Tên topping', initial: t.name);
        if (name == null) return;
        final priceStr = await _prompt('Giá topping', initial: t.price.toStringAsFixed(0));
        if (priceStr == null) return;
        final upd = await repo.adminUpdateTopping(
          Topping(id: t.id, name: name, price: double.tryParse(priceStr) ?? t.price, imageUrl: t.imageUrl),
        );
        final idx = tops.indexWhere((x) => x.id == t.id);
        setState(() => tops[idx] = upd);
      },
      onDelete: (t) async {
        await repo.adminDeleteTopping(t.id);
        setState(() => tops.removeWhere((x) => x.id == t.id));
      },
    );
  }

  // ---------- Table ----------
  Widget _buildTableTab() {
    return _crudList<TableSeat>(
      items: tables,
      title: (t) => t.name,
      subtitle: (t) => t.status == TableStatus.serving ? 'Đang phục vụ' : 'Trống',
      onCreate: () async {
        final name = await _prompt('Tên bàn (VD: Bàn 11)');
        if (name == null) return;
        final created = await repo.adminCreateTable(
          TableSeat(id: 0, name: name, status: TableStatus.empty, currentOrderTotal: 0, note: ''),
        );
        setState(() => tables.add(created));
      },
      onEdit: (t) async {
        final name = await _prompt('Tên bàn', initial: t.name);
        if (name == null) return;
        // đổi trạng thái nhanh
        final newStatus = t.status == TableStatus.serving ? TableStatus.empty : TableStatus.serving;
        final upd = await repo.adminUpdateTable(
          TableSeat(id: t.id, name: name, status: newStatus, currentOrderTotal: t.currentOrderTotal, note: t.note),
        );
        final idx = tables.indexWhere((x) => x.id == t.id);
        setState(() => tables[idx] = upd);
      },
      onDelete: (t) async {
        await repo.adminDeleteTable(t.id);
        setState(() => tables.removeWhere((x) => x.id == t.id));
      },
    );
  }

  // ---------- generic list ----------
  Widget _crudList<T>({
    required List<T> items,
    required String Function(T) title,
    required String Function(T) subtitle,
    required Future<void> Function(T) onEdit,
    required Future<void> Function(T) onDelete,
    required Future<void> Function() onCreate,
  }) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Thêm mới'),
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final it = items[i];
              return ListTile(
                title: Text(title(it)),
                subtitle: Text(subtitle(it)),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => onEdit(it)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => onDelete(it)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<String?> _prompt(String title, {String initial = ''}) async {
    final ctl = TextEditingController(text: initial);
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
}
