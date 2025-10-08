import '../../models/vendor_profile.dart';

abstract class VendorProfileState {}

class VendorProfileLoading extends VendorProfileState {}

class VendorProfileLoadings extends VendorProfileState {}

class VendorProfileLoaded extends VendorProfileState {
  final List<Product> products;
  final double? averageRating;
  final int? totalReviews;
  final VendorProfileResponse? vendorProfileResponse;
  final bool isFollowLoading;
  final bool isFiltering;

  // New fields for reviews
  final List<Review> reviewRating;
  final int reviewPage;
  final int reviewTotalPages;
  final bool isReviewFiltering;
  final StarBreakdown? starBreakdown;

  VendorProfileLoaded({
    required this.products,
    this.averageRating,
    this.totalReviews,
    this.vendorProfileResponse,
    this.isFollowLoading = false,
    this.reviewRating = const [],
    this.reviewPage = 1,
    this.reviewTotalPages = 1,
    this.isReviewFiltering = false,
    this.isFiltering = false,
    this.starBreakdown,
  });

  VendorProfileLoaded copyWith({
    List<Product>? products,
    double? averageRating,
    int? totalReviews,
    VendorProfileResponse? vendorProfileResponse,
    bool? isFollowLoading,
    List<Review>? reviewRating,
    int? reviewPage,
    int? reviewTotalPages,
    bool? isReviewFiltering,
    bool? isFiltering,
    StarBreakdown? starBreakdown,
  }) {
    return VendorProfileLoaded(
      products: products ?? this.products,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      vendorProfileResponse: vendorProfileResponse ?? this.vendorProfileResponse,
      isFollowLoading: isFollowLoading ?? this.isFollowLoading,
      reviewRating: reviewRating ?? this.reviewRating,
      reviewPage: reviewPage ?? this.reviewPage,
      reviewTotalPages: reviewTotalPages ?? this.reviewTotalPages,
      isReviewFiltering: isReviewFiltering ?? this.isReviewFiltering,
      isFiltering: isFiltering ?? this.isFiltering,
      starBreakdown: starBreakdown ?? this.starBreakdown,
    );
  }
}

class VendorProfileError extends VendorProfileState {
  final String message;
  VendorProfileError(this.message);
}

class VendorProfileErrors extends VendorProfileState {
  final String message;
  VendorProfileErrors(this.message);
}

class VendorStatusLoaded extends VendorProfileState {
  final String status;
  final bool isVerified;
  final bool isPhoneVerified;
  VendorStatusLoaded({required this.status, required this.isVerified, required this.isPhoneVerified});

  @override
  List<Object?> get props => [status, isVerified, isPhoneVerified];
}

class VendorStatusError extends VendorProfileState {
  final String message;
  VendorStatusError({required this.message});

  @override
  List<Object?> get props => [message];
}
