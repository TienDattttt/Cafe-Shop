import 'package:flutter/material.dart';
import '../../../data/models/table_seat.dart';
import '../../../core/utils/format_utils.dart';

class TableCard extends StatelessWidget {
  final TableSeat table;
  const TableCard({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    final color = table.status == TableStatus.empty ? Colors.green[100] : Colors.orange[100];
    final labelColor = table.status == TableStatus.empty ? Colors.green : Colors.orange;

    return Card(
      color: color,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(table.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 6),
        Text(table.status == TableStatus.empty ? 'Trống' : 'Đang phục vụ',
            style: TextStyle(color: labelColor, fontWeight: FontWeight.w600)),
        if (table.currentOrderTotal > 0)
          Text(FormatUtils.currency(table.currentOrderTotal),
              style: const TextStyle(color: Colors.black54)),
      ]),
    );
  }
}
