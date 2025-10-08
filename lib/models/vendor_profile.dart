
class VendorProfileResponse {
  final bool? success;
  final String? message;
  final VendorProfileData? data;

  VendorProfileResponse({this.success, this.message, this.data});

  factory VendorProfileResponse.fromJson(Map<String, dynamic> json) {
    return VendorProfileResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? VendorProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  VendorProfileResponse copyWith({
    bool? success,
    String? message,
    VendorProfileData? data,
  }) {
    return VendorProfileResponse(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}

class VendorProfileData {
  final String? id;
  final String? coverImage;
  final String? profileImage;
  final String? storeName;
  final String? description;
  final String? vendorId;
  final String? userName;
  final String? returnPolicy;
  final String? shippingDay;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? pinCode;
  final String? createdAt;
  final String? updatedAt;
  final bool? isVerified;
  final bool? isRejected;
  final String? reason;
  final Vendor? vendor;
  final List<Product> products;
  final List<Review> review;
  final bool? isFollowing;
  final int? followersCount;
  final double? averageRating;

  VendorProfileData({
    this.id,
    this.coverImage,
    this.profileImage,
    this.storeName,
    this.description,
    this.vendorId,
    this.userName,
    this.returnPolicy,
    this.shippingDay,
    this.street,
    this.city,
    this.state,
    this.country,
    this.pinCode,
    this.createdAt,
    this.updatedAt,
    this.isVerified,
    this.isRejected,
    this.reason,
    this.vendor,
    required this.products,
    required this.review,
    this.isFollowing,
    this.followersCount,
    this.averageRating,
  });

  factory VendorProfileData.fromJson(Map<String, dynamic> json) {
    return VendorProfileData(
      id: json['id']?.toString(),
      coverImage: json['coverImage']?.toString(),
      profileImage: json['profileImage']?.toString(),
      storeName: json['storeName']?.toString(),
      description: json['description']?.toString(),
      vendorId: json['vendorId']?.toString(),
      userName: json['userName']?.toString(),
      returnPolicy: json['returnPolicy']?.toString(),
      shippingDay: json['shippingDay']?.toString(),
      street: json['street']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      country: json['country']?.toString(),
      pinCode: json['pinCode']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      isVerified: json['isVerified'] as bool?,
      isRejected: json['isRejected'] as bool?,
      reason: json['reason']?.toString(),
      vendor: json['vendor'] != null ? Vendor.fromJson(json['vendor']) : null,
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      review: (json['reviews'] as List<dynamic>?)
          ?.map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      isFollowing: json['isFollowing'] as bool?,
      followersCount: json['followersCount'] as int?,
      averageRating: json['averageRating'] != null
          ? double.tryParse(json['averageRating'].toString())
          : null,
    );
  }

  VendorProfileData copyWith({
    String? id,
    String? coverImage,
    String? profileImage,
    String? storeName,
    String? description,
    String? vendorId,
    String? userName,
    String? returnPolicy,
    String? shippingDay,
    String? street,
    String? city,
    String? state,
    String? country,
    String? pinCode,
    String? createdAt,
    String? updatedAt,
    bool? isVerified,
    bool? isRejected,
    String? reason,
    Vendor? vendor,
    List<Product>? products,
    List<Review>? review,
    bool? isFollowing,
    int? followersCount,
    double? averageRating,
  }) {
    return VendorProfileData(
      id: id ?? this.id,
      coverImage: coverImage ?? this.coverImage,
      profileImage: profileImage ?? this.profileImage,
      storeName: storeName ?? this.storeName,
      description: description ?? this.description,
      vendorId: vendorId ?? this.vendorId,
      userName: userName ?? this.userName,
      returnPolicy: returnPolicy ?? this.returnPolicy,
      shippingDay: shippingDay ?? this.shippingDay,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pinCode: pinCode ?? this.pinCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVerified: isVerified ?? this.isVerified,
      isRejected: isRejected ?? this.isRejected,
      reason: reason ?? this.reason,
      vendor: vendor ?? this.vendor,
      products: products ?? this.products,
      review: review ?? this.review,
      isFollowing: isFollowing ?? this.isFollowing,
      followersCount: followersCount ?? this.followersCount,
      averageRating: averageRating ?? this.averageRating,
    );
  }
}

class Vendor {
  final String id;
  final String firstName;
  final String lastName;
  final String name;
  final String logoUrl;
  final String location;
  final String email;
  final String mobile;
  final String? city;
  final String? state;

  Vendor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.logoUrl,
    required this.location,
    required this.email,
    required this.mobile,
    this.city,
    this.state,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id']?.toString() ?? "",
      firstName: json['firstName']?.toString() ?? "",
      lastName: json['lastName']?.toString() ?? "",
      name: "${json['firstName'] ?? ""} ${json['lastName'] ?? ""}",
      logoUrl: "",
      location: json['city']?.toString() ?? "",
      email: json['email']?.toString() ?? "",
      mobile: json['mobile']?.toString() ?? "",
      city: json['city']?.toString(),
      state: json['state']?.toString(),
    );
  }

  Vendor copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? name,
    String? logoUrl,
    String? location,
    String? email,
    String? mobile,
    String? city,
    String? state,
  }) {
    return Vendor(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      location: location ?? this.location,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      city: city ?? this.city,
      state: state ?? this.state,
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double discountedPrice;
  final List<String> images;
  final String slug;
  final int stock;
  final String createdAt;
  final int rating;
  final int ratingCount;
  final bool isFav;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.discountedPrice,
    required this.images,
    required this.slug,
    required this.stock,
    required this.createdAt,
    required this.rating,
    required this.ratingCount,
    required this.isFav,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      description: json['description']?.toString() ?? "",
      price: (json['price'] != null) ? double.tryParse(json['price'].toString()) ?? 0 : 0,
      discountedPrice: (json['discountedPrice'] != null) ? double.tryParse(json['discountedPrice'].toString()) ?? 0 : 0,
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      slug: json['slug']?.toString() ?? "",
      stock: json['stock'] ?? 0,
      createdAt: json['createdAt']?.toString() ?? "",
      rating: (json['rating'] ?? 0).toInt(),
      ratingCount: json['ratingCount'] ?? 0,
      isFav: json['isFav'] ?? false,
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? discountedPrice,
    List<String>? images,
    String? slug,
    int? stock,
    String? createdAt,
    int? rating,
    int? ratingCount,
    bool? isFav,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      images: images ?? this.images,
      slug: slug ?? this.slug,
      stock: stock ?? this.stock,
      createdAt: createdAt ?? this.createdAt,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      isFav: isFav ?? this.isFav,
    );
  }

  @override
  List<Object?> get props => [id, isFav, rating, ratingCount];
}

class Review {
  final String id;
  final String? createdAt;
  final String? updatedAt;
  final String? productId;
  final String? userId;
  final int? impressedCount;
  final int? notImpressedCount;
  final double? rating;
  final String? purchasedVariation;
  final String? comment;
  final List<String> images;
  final ReviewUser? user;
  final ReviewProduct? product;

  Review({
    required this.id,
    this.createdAt,
    this.updatedAt,
    this.productId,
    this.userId,
    this.impressedCount,
    this.notImpressedCount,
    this.rating,
    this.purchasedVariation,
    this.comment,
    required this.images,
    this.user,
    this.product,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString() ?? "",
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      productId: json['productId']?.toString(),
      userId: json['userId']?.toString(),
      impressedCount: json['impressedCount'] as int?,
      notImpressedCount: json['notImpressedCount'] as int?,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      purchasedVariation: json['purchasedVeriation'] ?? "",
      comment: json['comment']?.toString(),
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
      user: json['user'] != null
          ? ReviewUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      product: json['product'] != null
          ? ReviewProduct.fromJson(json['product'] as Map<String, dynamic>)
          : null,
    );
  }
}

class StarBreakdown {
  final int one;
  final int two;
  final int three;
  final int four;
  final int five;

  StarBreakdown({
    required this.one,
    required this.two,
    required this.three,
    required this.four,
    required this.five,
  });

  factory StarBreakdown.fromJson(Map<String, dynamic> json) {
    return StarBreakdown(
      one: json['1'] ?? 0,
      two: json['2'] ?? 0,
      three: json['3'] ?? 0,
      four: json['4'] ?? 0,
      five: json['5'] ?? 0,
    );
  }
}

class ReviewUser {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? profilePhoto;

  ReviewUser({required this.id, this.firstName, this.lastName, this.profilePhoto});

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['id']?.toString() ?? "",
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      profilePhoto: json['profilePhoto']?.toString(),
    );
  }
}

class ReviewProduct {
  final String id;
  final String? name;
  final List<String> images;

  ReviewProduct({required this.id, this.name, required this.images});

  factory ReviewProduct.fromJson(Map<String, dynamic> json) {
    return ReviewProduct(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString(),
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
    );
  }
}
