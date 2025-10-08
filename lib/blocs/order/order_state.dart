import 'package:shop_cart/models/order.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  final List<Order> orders;
  OrdersLoaded({required this.orders});
}

class OrderDetailsLoaded extends OrderState {
  final Order order;
  OrderDetailsLoaded({required this.order});
}

class OrderCreatedSuccess extends OrderState {  // Keep only here
  final Order order;
  OrderCreatedSuccess({required this.order});
}

class OrderError extends OrderState {
  final String message;
  OrderError({required this.message});
}