class ReviewRatingResponse {
  final bool success;
  final String message;
  final List<Review> data;
  final ReviewMeta meta;

  ReviewRatingResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory ReviewRatingResponse.fromJson(Map<String, dynamic> json) {
    return ReviewRatingResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: ReviewMeta.fromJson(json['meta'] ?? {}),
    );
  }
}

class Review {
  final String id;
  final String createdAt;
  final String updatedAt;
  final String productId;
  final String userId;
  final int impressedCount;
  final int notImpressedCount;
  final int rating;
  final String purchasedVeriation;
  final String comment;
  final List<String> images;
  final ReviewUser user;
  final String userImpression;

  Review({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.productId,
    required this.userId,
    required this.impressedCount,
    required this.notImpressedCount,
    required this.rating,
    required this.purchasedVeriation,
    required this.comment,
    required this.images,
    required this.user,
    required this.userImpression,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      productId: json['productId'] ?? '',
      userId: json['userId'] ?? '',
      impressedCount: json['impressedCount'] ?? 0,
      notImpressedCount: json['notImpressedCount'] ?? 0,
      rating: json['rating'] ?? 0,
      purchasedVeriation: json['purchasedVeriation'] ?? '',
      comment: json['comment'] ?? '',
      images: (json['images'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      user: ReviewUser.fromJson(json['user'] ?? {}),
      userImpression: json['userImpression']?.toString() ?? '',
    );
  }
}

class ReviewUser {
  final String id;
  final String firstName;
  final String lastName;
  final String profilePhoto;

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
      profilePhoto: json['profilePhoto'] ?? '',
    );
  }
}

class ReviewMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final int averageRating;
  final int totalReviews;
  final StarBreakdown starBreakdown;
  final List<String> allAssets;

  ReviewMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.averageRating,
    required this.totalReviews,
    required this.starBreakdown,
    required this.allAssets,
  });

  factory ReviewMeta.fromJson(Map<String, dynamic> json) {
    return ReviewMeta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
      averageRating: json['averageRating'] ?? 0,
      totalReviews: json['totalReviews'] ?? 0,
      starBreakdown: StarBreakdown.fromJson(json['starBreakdown'] ?? {}),
      allAssets: json['allAssets'] != null
          ? List<String>.from(json['allAssets'])
          : [],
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
