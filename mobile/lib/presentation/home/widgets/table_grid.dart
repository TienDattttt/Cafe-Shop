import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import '../../../data/models/table_seat.dart';
import '../../menu/menu_page.dart';

class TableGrid extends StatelessWidget {
  final List<TableSeat> tables;

  const TableGrid({super.key, required this.tables});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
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
            position: badges.BadgePosition.bottomEnd(bottom: 8, end: 8),
            showBadge: isServing,
            badgeStyle: const badges.BadgeStyle(badgeColor: Colors.orange),
            badgeContent: Text(
              "${table.currentOrderTotal ~/ 1000}k",
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isServing ? Colors.orange[100] : Colors.green[100],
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
                        color: isServing ? Colors.orange : Colors.green,
                        size: 36),
                    const SizedBox(height: 8),
                    Text(table.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(isServing ? "Đang phục vụ" : "Trống",
                        style: TextStyle(
                            color: isServing ? Colors.orange : Colors.green,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
