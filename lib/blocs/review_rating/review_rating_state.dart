import 'package:equatable/equatable.dart';
import '../../models/review_rating_response.dart';

abstract class ReviewRatingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReviewRatingInitial extends ReviewRatingState {}

class ReviewRatingLoading extends ReviewRatingState {}

class ReviewRatingLoaded extends ReviewRatingState {
  final List<Review> reviewRating;
  final int page;
  final int averageRating;
  final int totalReviews;
  final StarBreakdown starBreakdown;
  final int totalPages;
  final bool hasMore;
  final bool isFiltering;
  final List<String> allAssets;

  ReviewRatingLoaded({
    required this.reviewRating,
    required this.page,
    required this.averageRating,
    required this.totalReviews,
    required this.starBreakdown,
    required this.totalPages,
    this.allAssets = const [],
    this.isFiltering = false,
  }) : hasMore = page < totalPages;

  ReviewRatingLoaded copyWith({
    List<Review>? reviewRating,
    int? page,
    int? averageRating,
    int? totalReviews,
    StarBreakdown? starBreakdown,
    int? totalPages,
    List<String>? allAssets,
    bool? isFiltering,
  }) {
    return ReviewRatingLoaded(
      reviewRating: reviewRating ?? this.reviewRating,
      page: page ?? this.page,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      starBreakdown: starBreakdown ?? this.starBreakdown,
      totalPages: totalPages ?? this.totalPages,
      allAssets: allAssets ?? this.allAssets,
      isFiltering: isFiltering ?? this.isFiltering,
    );
  }

  @override
  List<Object?> get props => [
    reviewRating,
    page,
    totalPages,
    hasMore,
    averageRating,
    totalReviews,
    starBreakdown,
    allAssets,
    isFiltering,
  ];
}

class ReviewRatingError extends ReviewRatingState {
  final String message;

  ReviewRatingError(this.message);

  @override
  List<Object?> get props => [message];
}

class ReviewRatingPostInitial extends ReviewRatingState {}

class ReviewRatingPostLoading extends ReviewRatingState {}

class ReviewRatingPostLoaded extends ReviewRatingState {

  @override
  List<Object?> get props => [];
}

class ReviewRatingPostError extends ReviewRatingState {
  final String message;

  ReviewRatingPostError(this.message);

  @override
  List<Object?> get props => [message];
}
