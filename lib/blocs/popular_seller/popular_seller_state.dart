import 'package:equatable/equatable.dart';
import '../../models/popular_seller_response.dart';

abstract class PopularSellerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PopularSellerInitial extends PopularSellerState {}

class PopularSellerLoading extends PopularSellerState {}

class PopularSellerLoaded extends PopularSellerState {
  final List<Store> popularSellerStore;
  final int page;
  final int totalPages;
  final bool hasMore;

  PopularSellerLoaded({
    required this.popularSellerStore,
    required this.page,
    required this.totalPages,
  }) : hasMore = page < totalPages;

  PopularSellerLoaded copyWith({
    List<Store>? popularSellerStore,
    int? page,
    int? totalPages,
  }) {
    return PopularSellerLoaded(
      popularSellerStore: popularSellerStore ?? this.popularSellerStore,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  @override
  List<Object?> get props => [popularSellerStore, page, totalPages, hasMore];
}

class PopularSellerError extends PopularSellerState {
  final String message;
  PopularSellerError(this.message);

  @override
  List<Object?> get props => [message];
}
