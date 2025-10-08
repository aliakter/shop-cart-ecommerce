import 'package:equatable/equatable.dart';

abstract class SingleCategoryEvent extends Equatable {
  const SingleCategoryEvent();

  @override
  List<Object?> get props => [];
}

class FetchSingleCategoryData extends SingleCategoryEvent {
  final String singleCatId;
  const FetchSingleCategoryData({required this.singleCatId});

  @override
  List<Object?> get props => [singleCatId];
}

class ResetSingleCategory extends SingleCategoryEvent {}

class FetchSimilarCategoryProductsData extends SingleCategoryEvent {
  final int page;
  final int limit;
  final String categoryId;
  final String vendorId;
  final bool refresh;

  const FetchSimilarCategoryProductsData({
    this.page = 1,
    this.limit = 10,
    required this.categoryId,
    required this.vendorId,
    this.refresh = false,
  });
}

class ResetSimilarCategoryProducts extends SingleCategoryEvent {}

class ToggleFavoriteEvent extends SingleCategoryEvent {
  final String productId;

  const ToggleFavoriteEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}


