import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/category.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/models/replay.dart';
import 'package:shop_cart/models/seller.dart';
import 'package:shop_cart/models/stream.dart';
import 'package:shop_cart/models/upcoming.dart';

class HomeState extends Equatable {
  final List<Category> categories;
  final List<LiveStream> ongoingStreams;
  final List<Replay> replays;
  final List<Deal> topDeals;
  final List<Deal> newArrivals;
  final List<Upcoming> upcoming;
  final List<Seller> popularSellers;
  final bool isLoading;
  final String? error;

  const HomeState({
    this.categories = const [],
    this.ongoingStreams = const [],
    this.replays = const [],
  this.topDeals = const [],
  this.newArrivals = const [],
    this.upcoming = const [],
    this.popularSellers = const [],
    this.isLoading = false,
    this.error,
  });

  HomeState copyWith({
    List<Category>? categories,
    List<LiveStream>? ongoingStreams,
    List<Replay>? replays,
  List<Deal>? topDeals,
  List<Deal>? newArrivals,
    List<Upcoming>? upcoming,
    List<Seller>? popularSellers,
    bool? isLoading,
    String? error,
  }) {
    return HomeState(
      categories: categories ?? this.categories,
      ongoingStreams: ongoingStreams ?? this.ongoingStreams,
      replays: replays ?? this.replays,
      topDeals: topDeals ?? this.topDeals,
  newArrivals: newArrivals ?? this.newArrivals,
      upcoming: upcoming ?? this.upcoming,
      popularSellers: popularSellers ?? this.popularSellers,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        categories,
        ongoingStreams,
        replays,
        topDeals,
  newArrivals,
        upcoming,
        popularSellers,
        isLoading,
        error,
      ];
}