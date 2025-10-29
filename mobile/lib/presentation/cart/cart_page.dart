import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/format_utils.dart';
import '../../data/repositories/api_repository.dart';
import '../payment/payment_page.dart';
import '../../data/models/table_seat.dart';
import '../../bloc/cart/cart_cubit.dart';

class CartPage extends StatelessWidget {
  final TableSeat table;
  const CartPage({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    final cartCubit = context.read<CartCubit>();
    final repo = ApiRepository();

    final items = cartCubit.state;
    final total = cartCubit.total;

    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: items.isEmpty
          ? const Center(child: Text('Chưa có món nào trong giỏ'))
          : ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i].name),
          subtitle:
          Text('Đơn giá: ${FormatUtils.currency(items[i].price)}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            onPressed: () => cartCubit.removeAt(i),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.payment),
          label: Text('Thanh toán (${FormatUtils.currency(total)})'),
          onPressed: items.isEmpty
              ? null
              : () async {
            try {
              // 1️⃣ Tạo order (backend tự lấy userId)
              final orderId = await repo.createOrder(
                tableId: table.id,
                orderType: 'EAT_IN',
              );

              // 2️⃣ Thêm chi tiết món
              for (final p in items) {
                await repo.addOrderDetail(
                  orderId: orderId,
                  productId: p.id,
                  quantity: 1,
                  price: p.price,
                );
              }

              // 3️⃣ Thanh toán
              await repo.payOrder(
                orderId: orderId,
                amount: total,
                paymentMethod: 'CASH',
              );

              if (context.mounted) {
                cartCubit.clear();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        PaymentPage(total: total, table: table),
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi thanh toán: $e')),
                );
              }
            }
          },
        ),
      ),
    );
  }
}
