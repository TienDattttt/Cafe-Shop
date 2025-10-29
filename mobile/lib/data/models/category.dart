class Category {
  final int id;
  final String name;
  final String? description;

  Category({
    required this.id,
    required this.name,
    this.description,
  });

  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: j['categoryId'] ?? j['category_id'] ?? j['id'] ?? 0,
    name: (j['categoryName'] ??
        j['category_name'] ??
        j['name'] ??
        '')
        .toString(),
    description: j['description']?.toString(),
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'categoryName': name,
      'description': description,
    };
    if (id != 0) map['categoryId'] = id; // OK vì dynamic
    return map;
  }
}
