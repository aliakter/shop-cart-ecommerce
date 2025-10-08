import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/single_category_response.dart';
import '../../models/category_product_response.dart';

abstract class SingleCategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SingleCategoryInitial extends SingleCategoryState {}

class SingleCategoryLoading extends SingleCategoryState {}

class SingleCategoryLoaded extends SingleCategoryState {
  final SingleCategoryResponse singleCategoryResponse;
  final List<Product> similarProducts;

  SingleCategoryLoaded({
    required this.singleCategoryResponse,
    this.similarProducts = const [],
  });

  SingleCategoryLoaded copyWith({
    SingleCategoryResponse? singleCategoryResponse,
    List<Product>? similarProducts,
  }) {
    return SingleCategoryLoaded(
      singleCategoryResponse:
      singleCategoryResponse ?? this.singleCategoryResponse,
      similarProducts: similarProducts ?? this.similarProducts,
    );
  }

  @override
  List<Object?> get props => [singleCategoryResponse, similarProducts];
}

class SingleCategoryError extends SingleCategoryState {
  final String message;
  SingleCategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
