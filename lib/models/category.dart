class Category {
  final String id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromRecord(Map<String, dynamic> record) {
    return Category(
      id: record['id'],
      name: record['name'] ?? '',
    );
  }
}