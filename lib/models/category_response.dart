import 'dart:convert';

class CategoryResponse {
  final List<Category> data;
  final Meta meta;

  CategoryResponse({required this.data, required this.meta});

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data']['data'] as List<dynamic>)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
    final meta = Meta.fromJson(json['data']['meta'] as Map<String, dynamic>);
    return CategoryResponse(data: list, meta: meta);
  }
}

class Category {
  final String id;
  final String name;
  final String description;
  final String slug;
  final String image;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double commission;
  final String type;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.slug,
    required this.image,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.commission,
    required this.type,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      image: json['image'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      commission: (json['commission'] is int)
          ? (json['commission'] as int).toDouble()
          : (json['commission'] is double)
          ? json['commission'] as double
          : double.tryParse('${json['commission']}') ?? 0.0,
      type: json['type'] as String? ?? '',
    );
  }
}

class Meta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Meta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 10,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}
