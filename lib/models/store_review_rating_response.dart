import '../../models/vendor_profile.dart';

class StoreReviewRatingResponse {
  final List<Review> reviews;
  final Pagination pagination;
  final Stats stats;

  StoreReviewRatingResponse({
    required this.reviews,
    required this.pagination,
    required this.stats,
  });

  factory StoreReviewRatingResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return StoreReviewRatingResponse(
      reviews: (data['reviews'] as List)
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(data['pagination']),
      stats: Stats.fromJson(data['stats']),
    );
  }
}

class Pagination {
  final int page;
  final int limit;
  final int total;
  final int pages;

  Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'],
      limit: json['limit'],
      total: json['total'],
      pages: json['pages'],
    );
  }
}

class Stats {
  final double averageRating;
  final int totalReviews;
  final StarBreakdown ratingDistribution;

  Stats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: json['totalReviews'],
      ratingDistribution: StarBreakdown.fromJson(json['ratingDistribution'] ?? {}),
    );
  }
}

