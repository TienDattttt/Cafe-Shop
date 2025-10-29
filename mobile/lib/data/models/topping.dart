class Topping {
  final int id;
  final String name;
  final double price;
  final String? imageUrl;

  Topping({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
  });

  factory Topping.fromJson(Map<String, dynamic> j) => Topping(
    id: j['toppingId'] ?? j['topping_id'] ?? j['id'] ?? 0,
    name: j['toppingName'] ?? j['topping_name'] ?? j['name'] ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    imageUrl: j['imageUrl'] ?? j['image_url'],
  );

  Map<String, dynamic> toJson() {
    final map = {
      'toppingName': name,
      'price': price,
      'imageUrl': imageUrl,
    };
    if (id != 0) map['toppingId'] = id;
    return map;
  }
}
