import 'package:equatable/equatable.dart';
import '../../models/category_response.dart';

abstract class CategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<Category> categories;
  final int page;
  final int totalPages;
  final bool hasMore;

  CategoryLoaded({
    required this.categories,
    required this.page,
    required this.totalPages,
  }) : hasMore = page < totalPages;

  CategoryLoaded copyWith({
    List<Category>? categories,
    int? page,
    int? totalPages,
  }) {
    return CategoryLoaded(
      categories: categories ?? this.categories,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  List<Object?> get props => [categories, page, totalPages, hasMore];
}

class CategoryError extends CategoryState {
  final String message;
  CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
