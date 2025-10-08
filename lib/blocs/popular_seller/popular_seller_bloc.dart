import 'package:bloc/bloc.dart';
import 'package:shop_cart/repositories/popular_seller_repository.dart';
import 'popular_seller_event.dart';
import 'popular_seller_state.dart';
import '../../models/popular_seller_response.dart';

class PopularSellerBloc extends Bloc<PopularSellerEvent, PopularSellerState> {
  final PopularSellerRepository repository;

  PopularSellerBloc({required this.repository}) : super(PopularSellerInitial()) {
    on<ResetPopularSeller>((event, emit) {
      emit(PopularSellerInitial());
    });
    on<FetchPopularSellerData>((event, emit) async {
      try {
        // Show loading only for first load or refresh
        if (event.refresh || state is! PopularSellerLoaded) {
          emit(PopularSellerLoading());
        }
        // Fetch data from repository
        final response = await repository.getPopularSeller();
        final List<Store> fetchedStores = response.data.stores;
        final totalPages = response.data.meta.totalPages;
        final currentPage = event.page;
        if (state is PopularSellerLoaded && !event.refresh) {
          final current = (state as PopularSellerLoaded).popularSellerStore;
          // Merge without duplicates based on store id
          final merged = [
            ...current,
            ...fetchedStores.where((store) => !current.any((x) => x.id == store.id))
          ];
          emit(PopularSellerLoaded(
            popularSellerStore: merged,
            page: currentPage,
            totalPages: totalPages,
          ));
        } else {
          // Fresh load or refresh
          emit(PopularSellerLoaded(
            popularSellerStore: fetchedStores,
            page: currentPage,
            totalPages: totalPages,
          ));
        }
      } catch (e) {
        emit(PopularSellerError(e.toString()));
      }
    });
  }
}
