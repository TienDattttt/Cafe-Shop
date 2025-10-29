import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/product.dart';
import '../../data/models/table_seat.dart';
import '../../data/models/category.dart';
import '../../data/repositories/api_repository.dart';
import '../../core/utils/format_utils.dart';
import '../cart/cart_page.dart';
import '../../bloc/cart/cart_cubit.dart';

class MenuPage extends StatefulWidget {
  final TableSeat table;
  const MenuPage({super.key, required this.table});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final repo = ApiRepository();
  List<Category> categories = [];
  List<Product> products = [];
  bool loading = true;
  int selectedCatId = 0;

  @override
  void initState() {
    super.initState();
    _loadInit();
  }

  Future<void> _loadInit() async {
    try {
      final cat = await repo.getCategories();
      final prod = await repo.getProducts();
      setState(() {
        categories = cat;
        products = prod;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Lỗi tải dữ liệu: $e")));
    }
  }

  Future<void> _filterByCategory(int? id) async {
    setState(() {
      selectedCatId = id ?? 0;
      loading = true;
    });
    try {
      final prod = await repo.getProducts(
          categoryId: selectedCatId == 0 ? null : selectedCatId);
      setState(() {
        products = prod;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Lỗi lọc món: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCubit = context.read<CartCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.table.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CartPage(table: widget.table),
              ),
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Row(
        children: [
          // Danh mục bên trái
          Container(
            width: 110,
            color: Colors.white,
            child: ListView(
              children: [
                ListTile(
                  selected: selectedCatId == 0,
                  selectedColor: Colors.orange,
                  title: const Text("Tất cả"),
                  onTap: () => _filterByCategory(0),
                ),
                ...categories.map(
                      (cat) => ListTile(
                    selected: selectedCatId == cat.id,
                    selectedColor: Colors.orange,
                    title: Text(cat.name),
                    onTap: () => _filterByCategory(cat.id),
                  ),
                ),
              ],
            ),
          ),
          // Danh sách món
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return GestureDetector(
                  onTap: () {
                    cartCubit.add(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Đã thêm ${p.name}")),
                    );
                  },
                  child: Card(
                    clipBehavior: Clip.hardEdge,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.local_cafe,
                            size: 48, color: Colors.brown),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            p.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(FormatUtils.currency(p.price),
                            style:
                            const TextStyle(color: Colors.orange)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
