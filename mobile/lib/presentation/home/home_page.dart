import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import '../../data/models/table_seat.dart';
import '../../data/repositories/api_repository.dart';
import '../menu/menu_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final repo = ApiRepository();
  List<TableSeat> tables = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    try {
      final data = await repo.getTables();
      setState(() {
        tables = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi tải bàn: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sơ đồ bàn")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadTables,
        child: GridView.count(
          crossAxisCount: 3,
          padding: const EdgeInsets.all(12),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: tables.map((table) {
            final isServing = table.status == TableStatus.serving;
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MenuPage(table: table)),
              ),
              child: badges.Badge(
                position:
                badges.BadgePosition.bottomEnd(bottom: 8, end: 8),
                showBadge: isServing && table.currentOrderTotal > 0,
                badgeStyle:
                const badges.BadgeStyle(badgeColor: Colors.orange),
                badgeContent: Text(
                  "${(table.currentOrderTotal / 1000).round()}k",
                  style:
                  const TextStyle(color: Colors.white, fontSize: 12),
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isServing
                        ? Colors.orange[100]
                        : Colors.green[100],
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.table_bar,
                            color:
                            isServing ? Colors.orange : Colors.green,
                            size: 36),
                        const SizedBox(height: 8),
                        Text(table.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        Text(isServing ? "Đang phục vụ" : "Trống",
                            style: TextStyle(
                                color: isServing
                                    ? Colors.orange
                                    : Colors.green,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
