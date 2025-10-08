import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/category_product/category_products_event.dart';
import 'package:shop_cart/blocs/category_product/category_products_state.dart';
import 'package:shop_cart/repositories/category_product_repository.dart';
import 'package:shop_cart/models/category_product_response.dart';

class CategoryProductsBloc extends Bloc<CategoryProductsEvent, CategoryProductsState> {
  final CategoryProductsRepository repository;
  final String? categoryId;

  CategoryProductsBloc({required this.repository, this.categoryId}) : super(CategoryProductsInitial()) {
    on<ResetCategoryProducts>((event, emit) {
      emit(CategoryProductsInitial());
    });
    on<FetchCategoryProductsData>((event, emit) async {
      try {
        if (event.refresh || state is! CategoryProductsLoaded) {
          emit(CategoryProductsLoading());
        }
        String? userId = await getCurrentUserId();
        // Fetch data from repository
        final CategoryProductResponse response = await repository.getCategoryProducts(
          page: event.page,
          limit: event.limit,
          categoryId: event.categoryId,
          userId: userId,
        );

        final List<Product> fetchedProducts = response.data.products;
        final Meta meta = response.data.meta;
        List<Product> mergedList = fetchedProducts;

        if (state is CategoryProductsLoaded && event.page > 1 && !event.refresh) {
          // Merge with existing data without duplicates
          final currentList = (state as CategoryProductsLoaded).categories;
          mergedList = [
            ...currentList,
            ...fetchedProducts.where((p) => !currentList.any((x) => x.id == p.id))
          ];
        }

        emit(CategoryProductsLoaded(
          categories: mergedList,
          page: meta.page,
          totalPages: meta.totalPages,
        ));
      } catch (e, st) {
        emit(CategoryProductsError(e.toString()));
      }
    });
    on<ToggleFavoriteEvent>((event, emit) async {
      if (state is CategoryProductsLoaded) {
        final currentState = state as CategoryProductsLoaded;
        try {
          final isFav = await repository.toggleFavorite(event.productId);

          final updatedProducts = currentState.categories.map((product) {
            if (product.id == event.productId) {
              return product.copyWith(isFav: isFav);
            }
            return product;
          }).toList();

          emit(currentState.copyWith(categories: updatedProducts));
        } catch (e) {
          emit(CategoryProductsError(e.toString()));
        }
      }
    });
  }
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userJsonString = prefs.getString('current_user');
    if (userJsonString == null) return null;
    final Map<String, dynamic> userMap = jsonDecode(userJsonString);
    return userMap['id']?.toString();
  }
}
