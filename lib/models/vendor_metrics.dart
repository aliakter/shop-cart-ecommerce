class VendorMetrics {
  final double averageRating;
  final int totalReviews;
  final int totalProducts;
  final int totalFollowers;
  final int totalFollowing;
  final int totalItemsSold;
  final String averageShippingTime;
  final List<String> sisterAccounts;

  VendorMetrics({
    required this.averageRating,
    required this.totalReviews,
    required this.totalProducts,
    required this.totalFollowers,
    required this.totalFollowing,
    required this.totalItemsSold,
    required this.averageShippingTime,
    this.sisterAccounts = const [],
  });

  factory VendorMetrics.fromJson(Map<String, dynamic> json) {
    return VendorMetrics(
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: json['totalReviews'] as int,
      totalProducts: json['totalProducts'] as int,
      totalFollowers: json['totalFollowers'] as int,
      totalFollowing: json['totalFollowing'] as int,
      totalItemsSold: json['totalItemsSold'] as int,
      averageShippingTime: json['averageShippingTime'] as String,
      sisterAccounts: List<String>.from(json['sisterAccounts'] ?? []),
    );
  }
}