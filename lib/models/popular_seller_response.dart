class VerifiedStoresResponse {
  final bool success;
  final String message;
  final VerifiedStoresData data;

  VerifiedStoresResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory VerifiedStoresResponse.fromJson(Map<String, dynamic> json) {
    return VerifiedStoresResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: VerifiedStoresData.fromJson(json['data'] ?? {}),
    );
  }
}

class VerifiedStoresData {
  final List<Store> stores;
  final Meta meta;

  VerifiedStoresData({
    required this.stores,
    required this.meta,
  });

  factory VerifiedStoresData.fromJson(Map<String, dynamic> json) {
    final storesJson = json['data'] as List<dynamic>? ?? [];  // <--- removed extra ['data']
    final metaJson = json['meta'] as Map<String, dynamic>? ?? {};

    return VerifiedStoresData(
      stores: storesJson.map((x) => Store.fromJson(x as Map<String, dynamic>)).toList(),
      meta: Meta.fromJson(metaJson),
    );
  }
}

class Store {
  final String id;
  final String coverImage;
  final String profileImage;
  final String storeName;
  final String description;
  final String vendorId;
  final String userName;
  final String returnPolicy;
  final int shippingDay;
  final String street;
  final String city;
  final String state;
  final String country;
  final String pinCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerified;
  final bool isRejected;
  final String reason;
  final Vendor vendor;

  Store({
    required this.id,
    required this.coverImage,
    required this.profileImage,
    required this.storeName,
    required this.description,
    required this.vendorId,
    required this.userName,
    required this.returnPolicy,
    required this.shippingDay,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.pinCode,
    required this.createdAt,
    required this.updatedAt,
    required this.isVerified,
    required this.isRejected,
    required this.reason,
    required this.vendor,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? '',
      coverImage: json['coverImage'] ?? '',
      profileImage: json['profileImage'] ?? '',
      storeName: json['storeName'] ?? '',
      description: json['description'] ?? '',
      vendorId: json['vendorId'] ?? '',
      userName: json['userName'] ?? '',
      returnPolicy: json['returnPolicy'] ?? '',
      shippingDay: json['shippingDay'] ?? 0,
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      pinCode: json['pinCode'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
      isVerified: json['isVerified'] ?? false,
      isRejected: json['isRejected'] ?? false,
      reason: json['reason'] ?? '',
      vendor: Vendor.fromJson(json['vendor'] ?? {}),
    );
  }
}

class Vendor {
  final String id;
  final String firstName;
  final String lastName;
  final String city;
  final String state;

  Vendor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.city,
    required this.state,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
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
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
