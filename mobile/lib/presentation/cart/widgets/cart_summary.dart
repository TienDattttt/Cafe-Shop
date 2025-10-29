import 'package:flutter/material.dart';
import '../../../core/utils/format_utils.dart';

class CartSummary extends StatelessWidget {
  final double total;
  final VoidCallback onPay;

  const CartSummary({
    super.key,
    required this.total,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Tổng: ${FormatUtils.currency(total)}',
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ElevatedButton.icon(
            onPressed: total == 0 ? null : onPay,
            icon: const Icon(Icons.payment),
            label: const Text('Thanh toán'),
          ),
        ],
      ),
    );
  }
}
