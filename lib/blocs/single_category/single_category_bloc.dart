import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/single_category/single_category_event.dart';
import 'package:shop_cart/blocs/single_category/single_category_state.dart';
import 'package:shop_cart/repositories/single_category_repository.dart';
import '../../models/category_product_response.dart';

class SingleCategoryBloc extends Bloc<SingleCategoryEvent, SingleCategoryState> {
  final SingleCategoryRepository repository;

  SingleCategoryBloc({required this.repository}) : super(SingleCategoryInitial()) {
    on<ResetSingleCategory>((event, emit) {
      emit(SingleCategoryInitial());
    });
    on<FetchSingleCategoryData>((event, emit) async {
      try {
        emit(SingleCategoryLoading());
        final response = await repository.getSingleCategory(singleCatId: event.singleCatId);
        emit(SingleCategoryLoaded(singleCategoryResponse: response));
      } catch (e) {
        emit(SingleCategoryError(e.toString()));
      }
    });
    on<FetchSimilarCategoryProductsData>((event, emit) async {
      try {
        String? userId = await getCurrentUserId();

        final response = await repository.getSimilarCategoryProducts(
          page: event.page,
          limit: event.limit,
          categoryId: event.categoryId,
          vendorId: event.vendorId,
          userId: userId,
        );

        final List<Product> fetchedProducts = response.data.products;
        if (state is SingleCategoryLoaded) {
          final current = state as SingleCategoryLoaded;
          emit(current.copyWith(similarProducts: fetchedProducts));
        }
      } catch (e) {
        emit(SingleCategoryError(e.toString()));
      }
    });
    on<ToggleFavoriteEvent>((event, emit) async {
      if (state is SingleCategoryLoaded) {
        final currentState = state as SingleCategoryLoaded;
        try {
          final isFav = await repository.toggleFavorite(event.productId);

          final updatedProducts = currentState.similarProducts.map((product) {
            if (product.id == event.productId) {
              return product.copyWith(isFav: isFav);
            }
            return product;
          }).toList();

          emit(currentState.copyWith(similarProducts: updatedProducts));
        } catch (e) {
          emit(SingleCategoryError(e.toString()));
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
