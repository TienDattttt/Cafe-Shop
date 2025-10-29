enum TableStatus { empty, serving }

class TableSeat {
  final int id;
  final String name;
  final TableStatus status;
  final int? currentOrderId;
  final double currentOrderTotal;
  final String? note;

  TableSeat({
    required this.id,
    required this.name,
    required this.status,
    this.currentOrderId,
    this.currentOrderTotal = 0,
    this.note,
  });

  factory TableSeat.fromJson(Map<String, dynamic> j) => TableSeat(
    id: j['tableId'] ?? j['table_id'] ?? j['id'] ?? 0,
    name: j['tableName'] ?? j['table_name'] ?? j['name'] ?? '',
    status: (j['status'] == true || j['status'] == 1)
        ? TableStatus.serving
        : TableStatus.empty,
    currentOrderId: j['currentOrderId'] ?? j['current_order_id'],
    currentOrderTotal:
    (j['totalAmount'] ?? j['total_amount'] ?? j['currentOrderTotal'] ?? 0)
        .toDouble(),
    note: j['note'],
  );

  Map<String, dynamic> toJson() {
    final map = {
      'tableName': name,
      'status': status == TableStatus.serving ? 1 : 0,
      'currentOrderId': currentOrderId,
      'totalAmount': currentOrderTotal,
      'note': note,
    };
    if (id != 0) map['tableId'] = id;
    return map;
  }
}
