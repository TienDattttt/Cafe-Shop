class Product {
  final int id;
  final String name;
  final double price;
  final int categoryId;
  final String? imageUrl;
  final String? description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.categoryId,
    this.imageUrl,
    this.description,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['productId'] ?? j['product_id'] ?? j['id'] ?? 0,
    name: j['productName'] ?? j['product_name'] ?? j['name'] ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    categoryId: j['categoryId'] ??
        j['category_id'] ??
        (j['category'] != null ? j['category']['categoryId'] : 0),
    imageUrl: j['imageUrl'] ?? j['image_url'],
    description: j['description'],
  );

  Map<String, dynamic> toJson() {
    final map = {
      'productName': name,
      'price': price,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'description': description,
    };
    if (id != 0) map['productId'] = id;
    return map;
  }
}
