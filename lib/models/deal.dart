class Deal {
  final String id;
  final String name;
  final String imageUrl;
  final String? price;
  final String? oldPrice;
  final String? discount;
  final String? color;
  final String? size;
  final String? category;
  final String? description;
  final String? conditionDetail;
  final bool? returnAvailable;
  final bool? codAvailable;
  final bool? replaceAvailable;
  final String? seller;
  final double? sellerRating;
  final int? sellerRatingsCount;
  final double? productRating;
  final int? ratingsCount;
  final int? reviewsCount;

  Deal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.price,
     this.oldPrice,
     this.discount,
   this.color,
     this.size,
     this.category,
     this.description,
  this.conditionDetail,
     this.returnAvailable,
     this.codAvailable,
     this.replaceAvailable,
     this.seller,
     this.sellerRating,
     this.sellerRatingsCount,
    this.productRating,
     this.ratingsCount,
     this.reviewsCount,
  });

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      oldPrice: json['oldPrice']?.toString() ?? '0',
      discount: json['discount']?.toString() ?? '0',
  // removed condition/brand (not used)
      color: json['color']?.toString() ?? '',
      size: json['size']?.toString() ?? '',
      category: json['category'] as String,
      description: json['description']?.toString() ?? '',
      conditionDetail: json['conditionDetail']?.toString() ?? '',
      returnAvailable: json['returnAvailable'] as bool? ?? false,
      codAvailable: json['codAvailable'] as bool? ?? false,
      replaceAvailable: json['replaceAvailable'] as bool? ?? false,
      seller: json['seller']?.toString() ?? '',
      sellerRating: (json['sellerRating'] as num?)?.toDouble() ?? 0.0,
      sellerRatingsCount: (json['sellerRatingsCount'] as int?) ?? 0,
      productRating: (json['productRating'] as num?)?.toDouble() ?? 0.0,
      ratingsCount: (json['ratingsCount'] as int?) ?? 0,
      reviewsCount: (json['reviewsCount'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'oldPrice': oldPrice,
  'discount': discount,
      'color': color,
      'size': size,
      'category':category,
      'description': description,
      'conditionDetail': conditionDetail,
      'returnAvailable': returnAvailable,
      'codAvailable': codAvailable,
      'replaceAvailable': replaceAvailable,
      'seller': seller,
      'sellerRating': sellerRating,
      'sellerRatingsCount': sellerRatingsCount,
      'productRating': productRating,
      'ratingsCount': ratingsCount,
      'reviewsCount': reviewsCount,
    };
  }
}