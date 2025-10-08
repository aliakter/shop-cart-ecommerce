import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/review_request_model.dart';

abstract class ReviewRatingEvent extends Equatable {
  const ReviewRatingEvent();

  @override
  List<Object?> get props => [];
}

class FetchReviewRatingData extends ReviewRatingEvent {
  final String productId;
  final String starFilter;
  final String sortBy;
  final int page;
  final int limit;
  final bool refresh; // true when pull-to-refresh

  const FetchReviewRatingData({
    required this.productId,
    required this.starFilter,
    required this.sortBy,
    this.page = 1,
    this.limit = 10,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [productId, starFilter, sortBy, page, limit, refresh];
}

class ResetReviewRating extends ReviewRatingEvent {}

class ReviewRatingPostEvent extends ReviewRatingEvent {
  final ReviewRequestModel reviewRequest;
  final String productId;

  const ReviewRatingPostEvent({required this.reviewRequest, required this.productId});

  @override
  List<Object?> get props => [reviewRequest, productId];
}
