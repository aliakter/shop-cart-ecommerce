import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/favourite/favourite_products_event.dart';
import 'package:shop_cart/blocs/favourite/favourite_products_state.dart';
import 'package:shop_cart/models/favourite_product_response.dart';
import 'package:shop_cart/repositories/favourite_product_repository.dart';

class FavouriteProductsBloc extends Bloc<FavouriteProductsEvent, FavouriteProductsState> {
  final FavouriteProductRepository repository;

  FavouriteProductsBloc({required this.repository}) : super(FavouriteProductsInitial()) {
    on<ResetFavouriteProducts>((event, emit) {
      emit(FavouriteProductsInitial());
    });
    on<FetchFavouriteProductsData>((event, emit) async {
      try {
        if (!event.refresh || state is! FavouriteProductsLoaded) {
          emit(FavouriteProductsLoading());
        }
        final FavouriteProductResponse response =
        await repository.getFavouriteProducts();
        emit(FavouriteProductsLoaded(favouriteProduct: response.products));
      } catch (e) {
        emit(FavouriteProductsError(e.toString()));
      }
    });
    on<ToggleFavoriteEvent>((event, emit) async {
      if (state is FavouriteProductsLoaded) {
        final currentState = state as FavouriteProductsLoaded;
        try {
          final isFav = await repository.toggleFavorite(event.productId);
          final updatedProducts = currentState.favouriteProduct
              .where((product) =>
          product.id != event.productId || isFav)
              .map((product) => product.id == event.productId
              ? product.copyWith(isFav: isFav)
              : product)
              .toList();
          emit(currentState.copyWith(favouriteProduct: updatedProducts));
          add(FetchFavouriteProductsData(refresh: true));
        } catch (e) {
          emit(FavouriteProductsError(e.toString()));
        }
      }
    });
  }
}
