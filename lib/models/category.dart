class Category {
  final String id;
  final String name;
  final String? imageUrl;
  final String? parentId;
  final List<Category> subcategories;

  Category({
    required this.id,
    required this.name,
    this.imageUrl,
    this.parentId,
    this.subcategories = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
      parentId: json['parentId'] as String?,
      subcategories: (json['subcategories'] as List<dynamic>?)
          ?.map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'parentId': parentId,
      'subcategories': subcategories.map((e) => e.toJson()).toList(),
    };
  }

  // Helper method to get the full category path
  String get fullPath {
    return [name, ...subcategories.map((e) => e.name)].join(' > ');
  }
}
