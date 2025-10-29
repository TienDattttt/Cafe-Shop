class OrderItem {
  final int orderDetailId;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final String? note;

  OrderItem({
    required this.orderDetailId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.note,
  });

  double get total => quantity * price;

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    orderDetailId: j['orderDetailId'] ?? j['order_detail_id'] ?? 0,
    productId: j['productId'] ?? j['product_id'] ?? 0,
    productName: j['productName'] ?? j['product_name'] ?? '',
    quantity: j['quantity'] ?? 1,
    price: (j['price'] as num?)?.toDouble() ?? 0,
    note: j['note'],
  );

  Map<String, dynamic> toJson() {
    final map = {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'note': note,
    };
    if (orderDetailId != 0) map['orderDetailId'] = orderDetailId;
    return map;
  }
}
