import 'package:equatable/equatable.dart';

abstract class PopularSellerEvent extends Equatable {
  const PopularSellerEvent();

  @override
  List<Object?> get props => [];
}

class FetchPopularSellerData extends PopularSellerEvent {
  final int page;
  final int limit;
  final bool refresh; // true when pull-to-refresh

  const FetchPopularSellerData({
    this.page = 1,
    this.limit = 10,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, limit, refresh];
}

class ResetPopularSeller extends PopularSellerEvent {}

