import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/category_product_response.dart';

abstract class CategoryProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CategoryProductsInitial extends CategoryProductsState {}

class CategoryProductsLoading extends CategoryProductsState {}

class CategoryProductsLoaded extends CategoryProductsState {
  final List<Product> categories;
  final int page;
  final int totalPages;
  final bool hasMore;

  CategoryProductsLoaded({
    required this.categories,
    required this.page,
    required this.totalPages,
  }) : hasMore = page < totalPages;

  CategoryProductsLoaded copyWith({
    List<Product>? categories,
    int? page,
    int? totalPages,
  }) {
    return CategoryProductsLoaded(
      categories: categories ?? this.categories,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  List<Object?> get props => [categories, page, totalPages, hasMore];
}

class CategoryProductsError extends CategoryProductsState {
  final String message;

  CategoryProductsError(this.message);
}
