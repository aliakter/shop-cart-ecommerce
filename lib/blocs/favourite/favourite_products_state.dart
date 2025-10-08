import 'package:equatable/equatable.dart';
import '../../models/favourite_product_response.dart';

abstract class FavouriteProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FavouriteProductsInitial extends FavouriteProductsState {}

class FavouriteProductsLoading extends FavouriteProductsState {}

class FavouriteProductsLoaded extends FavouriteProductsState {
  final List<Product> favouriteProduct;

  FavouriteProductsLoaded({required this.favouriteProduct});

  FavouriteProductsLoaded copyWith({List<Product>? favouriteProduct}) {
    return FavouriteProductsLoaded(
      favouriteProduct: favouriteProduct ?? this.favouriteProduct,
    );
  }

  @override
  List<Object?> get props => [favouriteProduct];
}

class FavouriteProductsError extends FavouriteProductsState {
  final String message;

  FavouriteProductsError(this.message);
}
