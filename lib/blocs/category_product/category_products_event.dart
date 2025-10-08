abstract class CategoryProductsEvent {}

class FetchCategoryProductsData extends CategoryProductsEvent {
  final int page;
  final int limit;
  final String categoryId;
  final bool refresh;

  FetchCategoryProductsData({
    this.page = 1,
    this.limit = 10,
    required this.categoryId,
    this.refresh = false,
  });
}

class ResetCategoryProducts extends CategoryProductsEvent {}

class ToggleFavoriteEvent extends CategoryProductsEvent {
  final String productId;

  ToggleFavoriteEvent(this.productId);

  List<Object?> get props => [productId];
}
