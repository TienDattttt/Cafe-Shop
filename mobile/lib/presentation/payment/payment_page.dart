import 'package:flutter/material.dart';
import '../../core/utils/format_utils.dart';
import '../../data/models/table_seat.dart';

class PaymentPage extends StatelessWidget {
  final double total;
  final TableSeat table;

  const PaymentPage({super.key, required this.total, required this.table});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bàn: ${table.name}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              'Tổng tiền: ${FormatUtils.currency(total)}',
              style:
              const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Hoàn tất'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thanh toán thành công!')),
                );
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
