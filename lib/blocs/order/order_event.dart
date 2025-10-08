import 'package:shop_cart/models/cart_get_response.dart';
import 'package:shop_cart/models/user.dart';

abstract class OrderEvent {}

class LoadOrders extends OrderEvent {}

class LoadOrderDetails extends OrderEvent {
  final String orderId;
  LoadOrderDetails(this.orderId);
}

class CancelOrder extends OrderEvent {
  final String orderId;
  CancelOrder(this.orderId);
}

class CreateOrder extends OrderEvent {
  final List<CartItemData> items;
  final User address;
  final String paymentMethod;

  CreateOrder({
    required this.items,
    required this.address,
    required this.paymentMethod,
  });
}