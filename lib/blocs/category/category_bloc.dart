import 'package:bloc/bloc.dart';
import 'category_event.dart';
import 'category_state.dart';
import '../../repositories/category_repository.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository repository;

  CategoryBloc({required this.repository}) : super(CategoryInitial()) {
    on<FetchCategoryData>((event, emit) async {
      try {
        // Show loading only if it's first load or refresh
        if (event.refresh || state is! CategoryLoaded) {
          emit(CategoryLoading());
        }

        final response = await repository.getActiveCategories(page: event.page, limit: event.limit);
        final fetched = response.data;
        final meta = response.meta;
        if (state is CategoryLoaded && event.page > 1 && !event.refresh) {
          // ✅ Prevent duplicates by using Set
          final current = (state as CategoryLoaded).categories;

          // Merge without duplicates (assuming Category has id)
          final merged = [
            ...current,
            ...fetched.where((c) => !current.any((x) => x.id == c.id))
          ];

          emit(CategoryLoaded(categories: merged, page: meta.page, totalPages: meta.totalPages));
        } else {
          // ✅ Fresh load or refresh (replace list)
          emit(CategoryLoaded(categories: fetched, page: meta.page, totalPages: meta.totalPages));
        }
      } catch (e, st) {
        emit(CategoryError(e.toString()));
      }
    });
  }
}
