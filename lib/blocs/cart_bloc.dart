// (Assume this is in a file like lib/blocs/cart/cart_cubit.dart)
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/models/cart_item.dart' show CartItem;

class CartState {
  final List<CartItem> items;
  CartState({required this.items});

  double get bagTotal =>
      items.fold(0, (sum, item) => sum + (item.oldPrice ?? item.price) * item.quantity);

  double get bagDiscount =>
      bagTotal - totalPrice;

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + (item.price * item.quantity));

  int get totalItems => items.length;
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(items: []));

  void addItem(CartItem newItem) {
    final index = state.items.indexWhere((item) =>
        item.name == newItem.name &&
        item.color == newItem.color &&
        item.size == newItem.size);

    if (index != -1) {
      final updatedItems = List<CartItem>.from(state.items);
      updatedItems[index] =
          updatedItems[index].copyWith(quantity: updatedItems[index].quantity + 1);
      emit(CartState(items: updatedItems));
    } else {
      emit(CartState(items: [...state.items, newItem]));
    }
  }

  void removeItem(CartItem item) {
    emit(CartState(items: state.items.where((i) => i != item).toList()));
  }

  void decreaseQuantity(CartItem item) {
    final index = state.items.indexOf(item);
    if (index != -1 && state.items[index].quantity > 1) {
      final updatedItems = List<CartItem>.from(state.items);
      updatedItems[index] =
          updatedItems[index].copyWith(quantity: updatedItems[index].quantity - 1);
      emit(CartState(items: updatedItems));
    } else {
      removeItem(item);
    }
  }

  void updateQuantity(CartItem item, int quantity) {
    final index = state.items.indexOf(item);
    if (index != -1) {
      final updatedItems = List<CartItem>.from(state.items);
      updatedItems[index] = updatedItems[index].copyWith(quantity: quantity);
      emit(CartState(items: updatedItems));
    }
  }

  void clearCart() {
    emit(CartState(items: []));
  }
}