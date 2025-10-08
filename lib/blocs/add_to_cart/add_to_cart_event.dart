import 'package:equatable/equatable.dart';
import 'package:shop_cart/models/cart_get_response.dart';

abstract class AddToCartEvent extends Equatable {
  const AddToCartEvent();

  @override
  List<Object?> get props => [];
}

class AddItem extends AddToCartEvent {
  final CartItemData item;
  const AddItem(this.item);

  @override
  List<Object?> get props => [item];
}

class RemoveItem extends AddToCartEvent {
  final CartItemData item;
  const RemoveItem(this.item);

  @override
  List<Object?> get props => [item];
}

class DecreaseQuantity extends AddToCartEvent {
  final CartItemData item;
  final int quantity;
  const DecreaseQuantity(this.item, this.quantity);

  @override
  List<Object?> get props => [item];
}

class UpdateQuantity extends AddToCartEvent {
  final CartItemData item;
  final int quantity;
  const UpdateQuantity(this.item, this.quantity);

  @override
  List<Object?> get props => [item, quantity];
}

class ClearCart extends AddToCartEvent {}

class AddToCartApiEvent extends AddToCartEvent {
  final String productId;
  final int quantity;
  final String selectedVariationId;

  const AddToCartApiEvent({
    required this.productId,
    required this.quantity,
    required this.selectedVariationId,
  });

  @override
  List<Object?> get props => [productId, quantity, selectedVariationId];
}

class FetchCartItems extends AddToCartEvent {}

