import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc({required HomeRepository repository})
      : _repository = repository,
        super(HomeState()) {
    on<FetchHomeData>(_onFetchHomeData);
  }

  Future<void> _onFetchHomeData(FetchHomeData event, Emitter<HomeState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final categories = await _repository.fetchCategories();
      final ongoingStreams = await _repository.fetchOngoingStreams();
      final replays = await _repository.fetchReplays();
      final topDeals = await _repository.fetchTopDeals();
      final newArrivals = await _repository.fetchNewArrivals();
      final upcoming = await _repository.fetchUpcoming();
      final popularSellers = await _repository.fetchPopularSellers();

      emit(state.copyWith(
        categories: categories,
        ongoingStreams: ongoingStreams,
        replays: replays,
        topDeals: topDeals,
        newArrivals: newArrivals,
        upcoming: upcoming,
        popularSellers: popularSellers,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }
}