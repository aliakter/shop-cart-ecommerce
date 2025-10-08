import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class FetchCategoryData extends CategoryEvent {
  final int page;
  final int limit;
  final bool refresh; // true when pull-to-refresh

  const FetchCategoryData({
    this.page = 1,
    this.limit = 10,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, limit, refresh];
}
