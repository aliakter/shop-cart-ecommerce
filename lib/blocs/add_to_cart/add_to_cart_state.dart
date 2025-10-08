import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/cart_get_response.dart';

class AddToCartState extends Equatable {
  final List<CartItemData> rawItems;

  const AddToCartState({
    this.rawItems = const [],
  });

  /// Original total (without discount)
  double get bagTotal =>
      rawItems.fold(0, (sum, item) => sum + item.lineTotal);

  /// Payable total (with discount)
  double get totalPrice =>
      rawItems.fold(0, (sum, item) => sum + item.lineTotalDiscounted);

  /// Total discount
  double get bagDiscount => bagTotal - totalPrice;

  /// Total items count
  int get totalItems =>
      rawItems.fold(0, (sum, item) => sum + item.quantity);

  /// Empty check
  bool get isEmpty => rawItems.isEmpty;

  @override
  List<Object?> get props => [rawItems];

  AddToCartState copyWith({
    List<CartItemData>? rawItems,
  }) {
    return AddToCartState(
      rawItems: rawItems ?? this.rawItems,
    );
  }
}
