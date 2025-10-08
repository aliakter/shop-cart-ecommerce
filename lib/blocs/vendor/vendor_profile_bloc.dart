import 'dart:convert';
import '../../models/vendor_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_event.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_state.dart';
import 'package:shop_cart/repositories/vendor_repository.dart';

class VendorProfileBloc extends Bloc<VendorProfileEvent, VendorProfileState> {
  final VendorProfileRepository vendorRepository;
  final String? storeId;

  VendorProfileBloc({required this.vendorRepository, this.storeId}) : super(VendorProfileLoading()) {
    on<FetchVendorProfile>((event, emit) async {
      try {
        String? userId = await getCurrentUserId();

        emit(VendorProfileLoadings());
        final response = await vendorRepository.fetchVendorProfile(storeId: event.storeId, userId: userId);
        emit(VendorProfileLoaded(vendorProfileResponse: response, products: response.data!.products));
      } catch (e) {
        emit(VendorProfileErrors(e.toString()));
      }
    });
    on<ToggleFavoriteEvent>((event, emit) async {
      if (state is VendorProfileLoaded) {
        final currentState = state as VendorProfileLoaded;

        // 1️⃣ Optimistic toggle
        final updatedProducts = currentState.products.map((product) {
          if (product.id == event.productId) {
            return product.copyWith(isFav: !product.isFav);
          }
          return product;
        }).toList();

        emit(VendorProfileLoaded(
          products: updatedProducts,
          vendorProfileResponse: currentState.vendorProfileResponse,
          averageRating: currentState.averageRating,
          totalReviews: currentState.totalReviews,
        ));

        try {
          // 2️⃣ Call API
          final isFav = await vendorRepository.toggleFavorite(event.productId);

          // 3️⃣ Sync API response
          final syncedProducts = updatedProducts.map((product) {
            if (product.id == event.productId) {
              return product.copyWith(isFav: isFav);
            }
            return product;
          }).toList();

          // 4️⃣ Fetch full updated products silently
          String? userId = await getCurrentUserId();
          final response = await vendorRepository.fetchVendorProfile(
            storeId: event.storeId,
            userId: userId,
          );

          emit(VendorProfileLoaded(
            products: response.data!.products,
            vendorProfileResponse: response,
            averageRating: currentState.averageRating,
            totalReviews: currentState.totalReviews,
          ));
        } catch (e) {
          // 5️⃣ Rollback in case of API failure
          final rollbackProducts = currentState.products.map((product) {
            if (product.id == event.productId) {
              return product.copyWith(isFav: !product.isFav);
            }
            return product;
          }).toList();

          emit(VendorProfileLoaded(
            products: rollbackProducts,
            vendorProfileResponse: currentState.vendorProfileResponse,
            averageRating: currentState.averageRating,
            totalReviews: currentState.totalReviews,
          ));

          emit(VendorProfileErrors(e.toString()));
        }
      }
    });
    on<ToggleFollowEvent>((event, emit) async {
      if (state is VendorProfileLoaded) {
        var currentState = state as VendorProfileLoaded;

        // 1️⃣ Set loading = true
        emit(currentState.copyWith(isFollowLoading: true));

        try {
          final response = await vendorRepository.toggleFollow(event.storeId);

          final updatedProfile = currentState.vendorProfileResponse!.copyWith(
            data: currentState.vendorProfileResponse!.data!.copyWith(
              isFollowing: response['isFollowing'],
              followersCount: response['followersCount'],
            ),
          );

          // 2️⃣ Update state with new profile & loading = false
          emit(currentState.copyWith(
            vendorProfileResponse: updatedProfile,
            isFollowLoading: false,
          ));
        } catch (e) {
          // If API fails, stop loading
          emit(currentState.copyWith(isFollowLoading: false));
          emit(VendorProfileErrors(e.toString()));
        }
      }
    });
    on<FetchVendorReviewRatingData>((event, emit) async {
      if (state is VendorProfileLoaded) {
        var currentState = state as VendorProfileLoaded;

        // 1️⃣ Show filtering loader
        if (currentState.reviewRating.isEmpty) {
          emit(currentState.copyWith(isReviewFiltering: true));
        } else {
          emit(currentState.copyWith(isFiltering: true));
        }

        try {
          final response = await vendorRepository.getReviewRating(
            storeId: event.storeId,
            starFilter: event.starFilter,
            sortBy: event.sortBy,
          );

          final fetchedReviews = response.reviews;
          final pagination = response.pagination;
          final stats = response.stats;

          List<Review> mergedReviews = fetchedReviews;
          if (event.page > 1) {
            mergedReviews = [
              ...currentState.reviewRating,
              ...fetchedReviews.where((r) => !currentState.reviewRating.any((e) => e.id == r.id)),
            ];
          }

          emit(currentState.copyWith(
            reviewRating: mergedReviews,
            averageRating: stats.averageRating.toDouble(),
            totalReviews: stats.totalReviews,
            starBreakdown: stats.ratingDistribution,
            isReviewFiltering: false,
            isFiltering: false,
            reviewPage: event.page,
            reviewTotalPages: pagination.pages,
          ));
        } catch (e) {
          emit(currentState.copyWith(isReviewFiltering: false, isFiltering: false));
          emit(VendorProfileErrors(e.toString()));
        }
      }
    });
    on<FetchVendorStatus>((event, emit) async {
      emit(VendorProfileLoading());
      try {
        final response = await vendorRepository.fetchVendorStatus();
        emit(VendorStatusLoaded(
          status: response['data']['status'] ?? '',
          isVerified: response['data']['store']?['isVerified'] ?? false,
          isPhoneVerified: response['data']['isPhoneVerified'] ?? false,
        ));
      } catch (e) {
        emit(VendorStatusError(message: e.toString()));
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
