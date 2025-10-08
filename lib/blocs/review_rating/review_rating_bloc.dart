import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/repositories/review_rating_repository.dart';
import 'review_rating_event.dart';
import 'review_rating_state.dart';

class ReviewRatingBloc extends Bloc<ReviewRatingEvent, ReviewRatingState> {
  final ReviewRatingRepository repository;

  ReviewRatingBloc({required this.repository}) : super(ReviewRatingInitial()) {
    on<ResetReviewRating>((event, emit) {
      emit(ReviewRatingInitial());
    });
    on<FetchReviewRatingData>((event, emit) async {
      try {
        // Show loading only if it's first load or refresh
        if (state is! ReviewRatingLoaded && !event.refresh) {
          emit(ReviewRatingLoading());
        }

        if (state is ReviewRatingLoaded && event.refresh) {
          emit((state as ReviewRatingLoaded).copyWith(isFiltering: true));
        }

        final response = await repository.getReviewRating(
          productId: event.productId,
          starFilter: event.starFilter,
          sortBy: event.sortBy,
        );
        final fetched = response.data;
        final meta = response.meta;
        if (state is ReviewRatingLoaded && event.page > 1 && !event.refresh) {
          // ✅ Prevent duplicates by using Set
          final current = (state as ReviewRatingLoaded).reviewRating;
          // Merge without duplicates (assuming Category has id)
          final merged = [
            ...current,
            ...fetched.where((c) => !current.any((x) => x.id == c.id)),
          ];

          emit(
            ReviewRatingLoaded(
              reviewRating: merged,
              averageRating: meta.averageRating,
              page: meta.page,
              totalReviews: meta.totalReviews,
              starBreakdown: meta.starBreakdown,
              totalPages: meta.page,
              allAssets: meta.allAssets,
            ),
          );
        } else {
          // ✅ Fresh load or refresh (replace list)
          emit(
            ReviewRatingLoaded(
              reviewRating: fetched,
              averageRating: meta.averageRating,
              page: meta.page,
              totalReviews: meta.totalReviews,
              starBreakdown: meta.starBreakdown,
              totalPages: meta.page,
              allAssets: meta.allAssets,
            ),
          );
        }
      } catch (e, st) {
        emit(ReviewRatingError(e.toString()));
      }
    });
    on<ReviewRatingPostEvent>((event, emit) async {
      emit(ReviewRatingLoading());
      try {
        await repository.postReview(reviewData: event.reviewRequest, productId: event.productId);
        emit(ReviewRatingPostLoaded());
      } catch (e) {
        emit(ReviewRatingPostError(e.toString()));
      }
    });
  }
}
