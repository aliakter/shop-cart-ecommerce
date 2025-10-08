abstract class FavouriteProductsEvent {}

class FetchFavouriteProductsData extends FavouriteProductsEvent {
  final bool refresh;

  FetchFavouriteProductsData({this.refresh = false});
}

class ResetFavouriteProducts extends FavouriteProductsEvent {}

class ToggleFavoriteEvent extends FavouriteProductsEvent {
  final String productId;

  ToggleFavoriteEvent(this.productId);

  List<Object?> get props => [productId];
}
