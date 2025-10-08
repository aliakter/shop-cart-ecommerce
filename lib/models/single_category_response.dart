import 'package:shop_cart/models/review_rating_response.dart';

class SingleCategoryResponse {
  final bool success;
  final String message;
  final ProductData? data;

  SingleCategoryResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory SingleCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SingleCategoryResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProductData.fromJson(json['data']) : null,
    );
  }
}

class ProductData {
  final String id;
  final String vendorId;
  final String categoryId;
  final String? productId;
  final List<String> images;
  final String brand;
  final String name;
  final String sku;
  final double price;
  final double discountedPrice;
  final int stock;
  final String status;
  final String stockStatus;
  final bool adminApproved;
  final bool isVisible;
  final String description;
  final String publisedDate;
  final String slug;
  final List<String> tags;
  final double weight;
  final String height;
  final String shippingMethod;
  final String? rma;
  final String width;
  final String length;
  final String createdAt;
  final String warehouseId;
  final String updatedAt;
  final Category category;
  final Warehouse warehouse;
  final Vendor vendor;
  final List<dynamic> specification;
  final List<ProductVariation> productVeriations;
  final Rating rating;
  final Rating vendorRating;
  final List<Review> reviews;
  final bool isFav;

  ProductData({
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
    required this.rma,
    required this.width,
    required this.length,
    required this.createdAt,
    required this.warehouseId,
    required this.updatedAt,
    required this.category,
    required this.warehouse,
    required this.vendor,
    required this.specification,
    required this.productVeriations,
    required this.rating,
    required this.vendorRating,
    required this.reviews,
    required this.isFav,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      id: json['id'] ?? '',
      vendorId: json['vendorId'] ?? '',
      categoryId: json['categoryId'] ?? '',
      productId: json['productId'],
      images: List<String>.from(json['images'] ?? []),
      brand: json['brand'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountedPrice: (json['discountedPrice'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      status: json['status'] ?? '',
      stockStatus: json['stockStatus'] ?? '',
      adminApproved: json['adminApproved'] ?? false,
      isVisible: json['isVisible'] ?? false,
      description: json['description'] ?? '',
      publisedDate: json['publisedDate'] ?? '',
      slug: json['slug'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      weight: (json['weight'] ?? 0).toDouble(),
      height: json['height'] ?? '',
      shippingMethod: json['shippingMethod'] ?? '',
      rma: json['RMA'],
      width: json['width'] ?? '',
      length: json['length'] ?? '',
      createdAt: json['createdAt'] ?? '',
      warehouseId: json['warehouseId'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      category: Category.fromJson(json['category'] ?? {}),
      warehouse: Warehouse.fromJson(json['warehouse'] ?? {}),
      vendor: Vendor.fromJson(json['vendor'] ?? {}),
      specification: json['specification'] ?? [],
      productVeriations: (json['productVeriations'] as List? ?? [])
          .map((e) => ProductVariation.fromJson(e))
          .toList(),
      rating: Rating.fromJson(json['rating'] ?? {}),
      vendorRating: Rating.fromJson(json['vendorRating'] ?? {}),
      reviews: (json['reviews'] as List? ?? [])
          .map((e) => Review.fromJson(e))
          .toList(),
      isFav: json['isFav'] ?? false,
    );
  }

}

class Category {
  final String id;
  final String name;
  final String slug;

  Category({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}

class Warehouse {
  final String id;
  final String name;
  final String address;
  final String userId;
  final String postCode;
  final String city;
  final String state;
  final String createdAt;
  final String updatedAt;

  Warehouse({
    required this.id,
    required this.name,
    required this.address,
    required this.userId,
    required this.postCode,
    required this.city,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      userId: json['userId'] ?? '',
      postCode: json['postCode'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}

class Vendor {
  final String id;
  final String storeName;
  final String firstName;
  final String lastName;
  final String? profilePhoto;
  final String city;
  final String state;
  final String role;
  final String status;
  final List<Store> store;

  Vendor({
    required this.id,
    required this.storeName,
    required this.firstName,
    required this.lastName,
    this.profilePhoto,
    required this.city,
    required this.state,
    required this.role,
    required this.status,
    required this.store,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] ?? '',
      storeName: json['storeName'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      profilePhoto: json['profilePhoto'],
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      store: json['Store'] != null
          ? List<Store>.from(json['Store'].map((x) => Store.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'storeName': storeName,
    'firstName': firstName,
    'lastName': lastName,
    'profilePhoto': profilePhoto,
    'city': city,
    'state': state,
    'role': role,
    'status': status,
    'Store': store.map((x) => x.toJson()).toList(),
  };
}

class Store {
  final String id;
  final String storeName;
  final String userName;
  final bool isVerified;
  final bool isRejected;
  final String? reason;
  final String? description;
  final String? profileImage;
  final String? coverImage;

  Store({
    required this.id,
    required this.storeName,
    required this.userName,
    required this.isVerified,
    required this.isRejected,
    this.reason,
    this.description,
    this.profileImage,
    this.coverImage,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? '',
      storeName: json['storeName'] ?? '',
      userName: json['userName'] ?? '',
      isVerified: json['isVerified'] ?? false,
      isRejected: json['isRejected'] ?? false,
      reason: json['reason'],
      description: json['description'],
      profileImage: json['profileImage'],
      coverImage: json['coverImage'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'storeName': storeName,
    'userName': userName,
    'isVerified': isVerified,
    'isRejected': isRejected,
    'reason': reason,
    'description': description,
    'profileImage': profileImage,
    'coverImage': coverImage,
  };
}


class ProductVariation {
  final String id;
  final String name;
  final List<String> images;
  final String sku;
  final double discountedPrice;
  final String stockStatus;
  final String status;
  final double weight;
  final String height;
  final String width;
  final String length;
  final String shippingMethod;
  final double price;
  final int stock;
  final String productId;
  final String createdAt;
  final String updatedAt;
  final String? variationsId;
  final String? variations;
  final List<ProductVariationAttribute> productVeriationAttributes;

  ProductVariation({
    required this.id,
    required this.name,
    required this.images,
    required this.sku,
    required this.discountedPrice,
    required this.stockStatus,
    required this.status,
    required this.weight,
    required this.height,
    required this.width,
    required this.length,
    required this.shippingMethod,
    required this.price,
    required this.stock,
    required this.productId,
    required this.createdAt,
    required this.updatedAt,
    required this.variationsId,
    required this.variations,
    required this.productVeriationAttributes,
  });

  factory ProductVariation.fromJson(Map<String, dynamic> json) {
    return ProductVariation(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      sku: json['sku'] ?? '',
      discountedPrice: (json['discountedPrice'] ?? 0).toDouble(),
      stockStatus: json['stockStatus'] ?? '',
      status: json['status'] ?? '',
      weight: (json['weight'] ?? 0).toDouble(),
      height: json['height'] ?? '',
      width: json['width'] ?? '',
      length: json['length'] ?? '',
      shippingMethod: json['shippingMethod'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      productId: json['productId'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      variationsId: json['variationsId'],
      variations: json['variations'],
      productVeriationAttributes:
      (json['productVeriationAttributes'] as List? ?? [])
          .map((e) => ProductVariationAttribute.fromJson(e))
          .toList(),
    );
  }
}

class ProductVariationAttribute {
  final String id;
  final String key;
  final String value;
  final String veriationId;
  final String createdAt;
  final String updatedAt;
  final String productVeriationsId;

  ProductVariationAttribute({
    required this.id,
    required this.key,
    required this.value,
    required this.veriationId,
    required this.createdAt,
    required this.updatedAt,
    required this.productVeriationsId,
  });

  factory ProductVariationAttribute.fromJson(Map<String, dynamic> json) {
    return ProductVariationAttribute(
      id: json['id'] ?? '',
      key: json['key'] ?? '',
      value: json['value'] ?? '',
      veriationId: json['veriationId'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      productVeriationsId: json['productVeriationsId'] ?? '',
    );
  }
}

class Rating {
  final int average;
  final int count;
  final StarBreakdown starBreakdown;

  Rating({required this.average, required this.count, required this.starBreakdown});

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      average: (json['average'] ?? 0).toInt(),
      count: json['count'] ?? 0,
      starBreakdown: StarBreakdown.fromJson(json['starBreakdown'] ?? {}),
    );
  }
}

class Review {
  final String id;
  final String createdAt;
  final String updatedAt;
  final String productId;
  final String userId;
  final double rating;
  final String comment;
  final List<String> images;
  final ReviewUser user;

  Review({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.productId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.images,
    required this.user,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      productId: json['productId'] ?? '',
      userId: json['userId'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      user: ReviewUser.fromJson(json['user'] ?? {}),
    );
  }
}

class ReviewUser {
  final String id;
  final String firstName;
  final String lastName;
  final String? profilePhoto;

  ReviewUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.profilePhoto,
  });

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      profilePhoto: json['profilePhoto'],
    );
  }
}
