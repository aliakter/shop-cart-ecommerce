import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_event.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_state.dart';
import 'package:shop_cart/models/cart_get_response.dart';
import 'package:shop_cart/repositories/cart_repository.dart';

class AddToCartBloc extends Bloc<AddToCartEvent, AddToCartState> {
  final CartRepository repository;

  AddToCartBloc({required this.repository}) : super(const AddToCartState()) {
    /// Add Item (local state update)
    on<AddItem>((event, emit) {
      final index = state.rawItems.indexWhere(
            (i) =>
        i.product.id == event.item.product.id &&
            i.selectedVariationId == event.item.selectedVariationId,
      );

      if (index != -1) {
        // already exists -> update quantity
        final updatedItems = List<CartItemData>.from(state.rawItems);
        final existing = updatedItems[index];
        updatedItems[index] = CartItemData(
          id: existing.id,
          userId: existing.userId,
          productId: existing.productId,
          createdAt: existing.createdAt,
          quantity: existing.quantity + event.item.quantity,
          selectedVariationId: existing.selectedVariationId,
          updatedAt: existing.updatedAt,
          product: existing.product,
          selectedVariation: existing.selectedVariation,
        );
        emit(state.copyWith(rawItems: updatedItems));
      } else {
        // new item
        emit(state.copyWith(rawItems: [...state.rawItems, event.item]));
      }
    });

    /// Remove Item
    on<RemoveItem>((event, emit) {
      final updatedItems = List<CartItemData>.from(state.rawItems)
        ..removeWhere((i) =>
        i.product.id == event.item.product.id &&
            i.selectedVariationId == event.item.selectedVariationId);
      emit(state.copyWith(rawItems: updatedItems));
    });

    /// Decrease Quantity
    on<DecreaseQuantity>((event, emit) {
      final index = state.rawItems.indexWhere(
            (i) =>
        i.product.id == event.item.product.id &&
            i.selectedVariationId == event.item.selectedVariationId,
      );

      if (index != -1) {
        final updatedItems = List<CartItemData>.from(state.rawItems);
        final current = updatedItems[index];
        if (current.quantity > 1) {
          updatedItems[index] = CartItemData(
            id: current.id,
            userId: current.userId,
            productId: current.productId,
            createdAt: current.createdAt,
            quantity: current.quantity - 1,
            selectedVariationId: current.selectedVariationId,
            updatedAt: current.updatedAt,
            product: current.product,
            selectedVariation: current.selectedVariation,
          );
        } else {
          updatedItems.removeAt(index);
        }
        emit(state.copyWith(rawItems: updatedItems));
      }
    });

    /// Update Quantity
    on<UpdateQuantity>((event, emit) {
      final index = state.rawItems.indexWhere(
            (i) =>
        i.product.id == event.item.product.id &&
            i.selectedVariationId == event.item.selectedVariationId,
      );

      if (index != -1) {
        final updatedItems = List<CartItemData>.from(state.rawItems);
        final current = updatedItems[index];
        updatedItems[index] = CartItemData(
          id: current.id,
          userId: current.userId,
          productId: current.productId,
          createdAt: current.createdAt,
          quantity: event.quantity,
          selectedVariationId: current.selectedVariationId,
          updatedAt: current.updatedAt,
          product: current.product,
          selectedVariation: current.selectedVariation,
        );
        emit(state.copyWith(rawItems: updatedItems));
      }
    });

    /// Clear Cart
    on<ClearCart>((event, emit) {
      emit(const AddToCartState(rawItems: []));
    });

    /// Add to cart via API
    on<AddToCartApiEvent>((event, emit) async {
      try {
        final success = await repository.addToCart(
          event.productId,
          event.quantity,
          event.selectedVariationId,
        );
        if (success) {
          // add(AddItem(event.item));
        } else {
          print("❌ Failed to add to cart");
        }
      } catch (e) {
        print("❌ Add to cart error: $e");
      }
    });

    /// Fetch cart items from API
    on<FetchCartItems>((event, emit) async {
      try {
        final items = await repository.fetchCartItems();
        emit(state.copyWith(rawItems: items));
      } catch (e) {
        print("❌ Fetch cart error: $e");
        emit(state.copyWith(rawItems: []));
      }
    });
  }
}
