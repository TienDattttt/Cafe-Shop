import 'package:flutter/material.dart';
import '../../data/repositories/api_repository.dart';
import '../../data/models/product.dart';
import '../../data/models/category.dart';

class AdminProductPage extends StatefulWidget {
  const AdminProductPage({super.key});

  @override
  State<AdminProductPage> createState() => _AdminProductPageState();
}

class _AdminProductPageState extends State<AdminProductPage> {
  final repo = ApiRepository();
  List<Product> products = [];
  List<Category> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await Future.wait([
        repo.adminGetProducts(),
        repo.adminGetCategories(),
      ]);
      products = res[0] as List<Product>;
      categories = res[1] as List<Category>;
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi tải sản phẩm: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  Category? _catById(int id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => Category(id: 0, name: 'Không xác định'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 Quản lý Sản phẩm'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createProduct,
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          itemCount: products.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final p = products[i];
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets${p.imageUrl}',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                ),
              ),
              title: Text(p.name),
              subtitle: Text(
                  '${_catById(p.categoryId)?.name ?? ''} • ${p.price.toStringAsFixed(0)}đ'),
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') await _editProduct(p);
                  if (value == 'delete') await _deleteProduct(p);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Sửa')),
                  const PopupMenuItem(value: 'delete', child: Text('Xoá')),
                ],
              ),
              onTap: () => _showDetail(p),
            );
          },
        ),
      ),
    );
  }

  Future<void> _createProduct() async {
    final result = await _productDialog();
    if (result == null) return;
    try {
      final created = await repo.adminCreateProduct(result);
      setState(() => products.add(created));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi thêm sản phẩm: $e')));
    }
  }

  Future<void> _editProduct(Product p) async {
    final result = await _productDialog(product: p);
    if (result == null) return;
    try {
      final updated = await repo.adminUpdateProduct(result);
      final idx = products.indexWhere((x) => x.id == p.id);
      if (idx != -1) setState(() => products[idx] = updated);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi cập nhật: $e')));
    }
  }

  Future<void> _deleteProduct(Product p) async {
    final ok = await _confirm('Xoá "${p.name}"?');
    if (ok != true) return;
    try {
      await repo.adminDeleteProduct(p.id);
      setState(() => products.removeWhere((x) => x.id == p.id));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi xoá: $e')));
    }
  }

  Future<Product?> _productDialog({Product? product}) async {
    final nameCtl = TextEditingController(text: product?.name ?? '');
    final priceCtl = TextEditingController(
        text: product != null ? product.price.toStringAsFixed(0) : '');
    final descCtl = TextEditingController(text: product?.description ?? '');
    final imgCtl = TextEditingController(text: product?.imageUrl ?? '');
    int categoryId = product?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : 1);

    return showDialog<Product>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(product == null ? 'Thêm Sản phẩm' : 'Sửa Sản phẩm'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Tên sản phẩm')),
              TextField(controller: priceCtl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Giá (VNĐ)')),
              DropdownButtonFormField<int>(
                value: categoryId,
                decoration: const InputDecoration(labelText: 'Loại sản phẩm'),
                items: categories
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => categoryId = v ?? categoryId,
              ),
              TextField(controller: imgCtl, decoration: const InputDecoration(labelText: 'Đường dẫn ảnh (/Images/...)')),
              TextField(controller: descCtl, maxLines: 2, decoration: const InputDecoration(labelText: 'Mô tả')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              final p = Product(
                id: product?.id ?? 0,
                categoryId: categoryId,
                name: nameCtl.text.trim(),
                price: double.tryParse(priceCtl.text.trim()) ?? 0,
                imageUrl: imgCtl.text.trim(),
                description: descCtl.text.trim(),
              );
              Navigator.pop(context, p);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDetail(Product p) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(p.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset('assets${p.imageUrl}', width: 200, height: 150, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 80)),
            const SizedBox(height: 12),
            Text('Giá: ${p.price.toStringAsFixed(0)} đ'),
            Text('Loại: ${_catById(p.categoryId)?.name ?? ''}'),
            Text('Mô tả: ${p.description ?? ''}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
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
