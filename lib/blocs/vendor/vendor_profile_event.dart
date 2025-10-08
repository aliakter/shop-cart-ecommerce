import 'package:shop_cart/models/product.dart';

abstract class VendorProfileEvent {}

class FetchVendorProducts extends VendorProfileEvent {}

class AddProduct extends VendorProfileEvent {
  final Product product;
  AddProduct(this.product);
}

class FetchVendorProfile extends VendorProfileEvent {
  final String storeId;
  FetchVendorProfile({required this.storeId});

  List<Object?> get props => [storeId];
}

class ToggleFollowEvent extends VendorProfileEvent {
  final String storeId;

  ToggleFollowEvent(this.storeId);
}

class ToggleFavoriteEvent extends VendorProfileEvent {
  final String productId;
  final String storeId;

  ToggleFavoriteEvent(this.productId, this.storeId);

  List<Object?> get props => [productId, storeId];
}

class FetchVendorReviewRatingData extends VendorProfileEvent {
  final String storeId;
  final String starFilter;
  final String sortBy;
  final int page;
  final int limit;
  final bool refresh; // true when pull-to-refresh

  FetchVendorReviewRatingData({
    required this.storeId,
    required this.starFilter,
    required this.sortBy,
    this.page = 1,
    this.limit = 10,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [storeId, starFilter, sortBy, page, limit, refresh];
}

class ResetReviewRating extends VendorProfileEvent {}

class FetchVendorStatus extends VendorProfileEvent {}
