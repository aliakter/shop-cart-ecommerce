class CategoryProductResponse {
  final bool success;
  final String message;
  final CategoryProductData data;

  CategoryProductResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CategoryProductResponse.fromJson(Map<String, dynamic> json) {
    return CategoryProductResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: CategoryProductData.fromJson(json['data']),
    );
  }
}

class CategoryProductData {
  final List<Product> products;
  final Meta meta;

  CategoryProductData({required this.products, required this.meta});

  factory CategoryProductData.fromJson(Map<String, dynamic> json) {
    final productList = (json['data'] as List<dynamic>? ?? [])
        .map((e) => Product.fromJson(e))
        .toList();

    return CategoryProductData(
      products: productList,
      meta: Meta.fromJson(json['meta']),
    );
  }
}

class Product {
  final String id;
  final String vendorId;
  final String categoryId;
  final String productId;
  final List<String> images;
  final String brand;
  final String name;
  final String sku;
  final int price;
  final int discountedPrice;
  final int stock;
  final String status;
  final String stockStatus;
  final bool adminApproved;
  final bool isVisible;
  final String description;
  final DateTime publisedDate;
  final String slug;
  final List<String> tags;
  final double weight;
  final String height;
  final String shippingMethod;
  final String RMA;
  final String width;
  final String length;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Category category;
  final Vendor vendor;
  final Rating rating;
  final Rating vendorRating;
  final bool isFav;

  Product({
    required this.id,
    required this.vendorId,
    required this.categoryId,
    required this.productId,
    required this.images,
    required this.brand,
    required this.name,
    required this.sku,
    required this.price,
    required this.discountedPrice,
    required this.stock,
    required this.status,
    required this.stockStatus,
    required this.adminApproved,
    required this.isVisible,
    required this.description,
    required this.publisedDate,
    required this.slug,
    required this.tags,
    required this.weight,
    required this.height,
    required this.shippingMethod,
    required this.RMA,
    required this.width,
    required this.length,
    required this.createdAt,
    required this.updatedAt,
    required this.category,
    required this.vendor,
    required this.rating,
    required this.vendorRating,
    required this.isFav,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      vendorId: json['vendorId'] ?? '',
      categoryId: json['categoryId'] ?? '',
      productId: json['productId'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      brand: json['brand'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      price: (json['price'] ?? 0).toInt(),
      discountedPrice: (json['discountedPrice'] ?? 0).toInt(),
      stock: json['stock'] ?? 0,
      status: json['status'] ?? '',
      stockStatus: json['stockStatus'] ?? '',
      adminApproved: json['adminApproved'] ?? false,
      isVisible: json['isVisible'] ?? true,
      description: json['description'] ?? '',
      publisedDate: DateTime.parse(json['publisedDate']),
      slug: json['slug'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      height: json['height'] ?? '',
      shippingMethod: json['shippingMethod'] ?? '',
      RMA: json['RMA'] ?? '',
      width: json['width'] ?? '',
      length: json['length'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      category: Category.fromJson(json['category']),
      vendor: Vendor.fromJson(json['vendor']),
      rating: Rating.fromJson(json['rating'] ?? {}),
      vendorRating: Rating.fromJson(json['vendorRating'] ?? {}),
      isFav: json['isFav'] ?? false,
    );
  }

  /// 🔥 copyWith যোগ করা হলো
  Product copyWith({
    String? id,
    String? vendorId,
    String? categoryId,
    String? productId,
    List<String>? images,
    String? brand,
    String? name,
    String? sku,
    int? price,
    int? discountedPrice,
    int? stock,
    String? status,
    String? stockStatus,
    bool? adminApproved,
    bool? isVisible,
    String? description,
    DateTime? publisedDate,
    String? slug,
    List<String>? tags,
    double? weight,
    String? height,
    String? shippingMethod,
    String? RMA,
    String? width,
    String? length,
    DateTime? createdAt,
    DateTime? updatedAt,
    Category? category,
    Vendor? vendor,
    Rating? rating,
    Rating? vendorRating,
    bool? isFav,
  }) {
    return Product(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      categoryId: categoryId ?? this.categoryId,
      productId: productId ?? this.productId,
      images: images ?? this.images,
      brand: brand ?? this.brand,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      stock: stock ?? this.stock,
      status: status ?? this.status,
      stockStatus: stockStatus ?? this.stockStatus,
      adminApproved: adminApproved ?? this.adminApproved,
      isVisible: isVisible ?? this.isVisible,
      description: description ?? this.description,
      publisedDate: publisedDate ?? this.publisedDate,
      slug: slug ?? this.slug,
      tags: tags ?? this.tags,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      RMA: RMA ?? this.RMA,
      width: width ?? this.width,
      length: length ?? this.length,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      vendor: vendor ?? this.vendor,
      rating: rating ?? this.rating,
      vendorRating: vendorRating ?? this.vendorRating,
      isFav: isFav ?? this.isFav,
    );
  }
}

class Category {
  final String id;
  final String name;
  final String slug;

  Category({required this.id, required this.name, required this.slug});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}

class Vendor {
  final String id;
  final String storeName;
  final String firstName;
  final String lastName;

  Vendor({required this.id, required this.storeName, required this.firstName, required this.lastName});

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] ?? '',
      storeName: json['storeName'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
    );
  }
}

class Rating {
  final int average;
  final int count;

  Rating({required this.average, required this.count});

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      average: (json['average'] ?? 0).toInt(),
      count: json['count'] ?? 0,
    );
  }
}

class Meta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Meta({required this.total, required this.page, required this.limit, required this.totalPages});

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
