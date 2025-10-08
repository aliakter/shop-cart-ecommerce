import 'package:shop_cart/models/user.dart';

class Product {
  final String id;
  final String vendorId;
  final String title;
  final String description;
  final double price;
  final double msrp; // Manufacturer's suggested retail price
  final List<String> imageUrls;
  final String category;
  final String? subCategory;
  final bool isNew; // true for new, false for used
  final bool hasVariants;
  final String? color; // Only if hasVariants is true
  final int stockQuantity;
  final String address;
  final String? contactName;
  final String? contactPhone;
  final double? length; // in cm
  final double? width; // in cm
  final double? height; // in cm
  final double? weight; // in kg
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isFeatured;
  final double? rating;
  final int? reviewCount;

  Product({
    required this.id,
    required this.vendorId,
    required this.title,
    required this.description,
    required this.price,
    required this.msrp,
    required this.imageUrls,
    required this.category,
    this.subCategory,
    required this.isNew,
    required this.hasVariants,
    this.color,
    required this.stockQuantity,
    required this.address,
    this.contactName,
    this.contactPhone,
    this.length,
    this.width,
    this.height,
    this.weight,
    required this.createdAt,
    this.updatedAt,
    this.isFeatured = false,
    this.rating,
    this.reviewCount,
  });

  Product copyWith({
    String? id,
    String? vendorId,
    String? title,
    String? description,
    double? price,
    double? msrp,
    List<String>? imageUrls,
    String? category,
    String? subCategory,
    String? brand,
    bool? isNew,
    bool? hasVariants,
    String? color,
    int? stockQuantity,
    String? address,
    String? contactName,
    String? contactPhone,
    double? length,
    double? width,
    double? height,
    double? weight,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFeatured,
    double? rating,
    int? reviewCount,
  }) {
    return Product(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      msrp: msrp ?? this.msrp,
      imageUrls: imageUrls ?? this.imageUrls,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      isNew: isNew ?? this.isNew,
      hasVariants: hasVariants ?? this.hasVariants,
      color: color ?? this.color,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      address: address ?? this.address,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFeatured: isFeatured ?? this.isFeatured,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      vendorId: json['vendorId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      msrp: (json['msrp'] as num).toDouble(),
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      category: json['category'] as String,
      subCategory: json['subCategory'] as String?,
      isNew: json['isNew'] as bool,
      hasVariants: json['hasVariants'] as bool,
      color: json['color'] as String?,
      stockQuantity: json['stockQuantity'] as int,
      address: json['address'] as String,
      contactName: json['contactName'] as String?,
      contactPhone: json['contactPhone'] as String?,
      length: json['length'] != null ? (json['length'] as num).toDouble() : null,
      width: json['width'] != null ? (json['width'] as num).toDouble() : null,
      height: json['height'] != null ? (json['height'] as num).toDouble() : null,
      weight: json['weight'] != null ? (json['weight'] as num).toDouble() : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      isFeatured: json['isFeatured'] as bool? ?? false,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['reviewCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendorId': vendorId,
      'title': title,
      'description': description,
      'price': price,
      'msrp': msrp,
      'imageUrls': imageUrls,
      'category': category,
      'subCategory': subCategory,
      'isNew': isNew,
      'hasVariants': hasVariants,
      'color': color,
      'stockQuantity': stockQuantity,
      'address': address,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'length': length,
      'width': width,
      'height': height,
      'weight': weight,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isFeatured': isFeatured,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }
}