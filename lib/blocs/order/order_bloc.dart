// blocs/order/order_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/order/order_event.dart';
import 'package:shop_cart/blocs/order/order_state.dart';
import 'package:shop_cart/models/order.dart';
import 'package:shop_cart/repositories/order_repository.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  OrderBloc({required this.orderRepository}) : super(OrderInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<LoadOrderDetails>(_onLoadOrderDetails);
    on<CancelOrder>(_onCancelOrder);
    on<CreateOrder>(_onCreateOrder); // Add this line to register the handler
  }

  Future<void> _onLoadOrders(LoadOrders event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      final orders = orderRepository.getOrders();
      emit(OrdersLoaded(orders: orders));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onLoadOrderDetails(LoadOrderDetails event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      final order = orderRepository.getOrder(event.orderId);
      if (order != null && order.id.isNotEmpty) {
        emit(OrderDetailsLoaded(order: order));
      } else {
        emit(OrderError(message: 'Order not found'));
      }
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onCancelOrder(CancelOrder event, Emitter<OrderState> emit) async {
    try {
      orderRepository.updateOrderStatus(event.orderId, OrderStatus.cancelled);
      final order = orderRepository.getOrder(event.orderId);
      if (order != null) {
        emit(OrderDetailsLoaded(order: order));
      }
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  // Add this new handler method for CreateOrder event
  Future<void> _onCreateOrder(CreateOrder event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      // final order = await orderRepository.createOrder(
      //   event.items,
      //   event.address,
      //   event.paymentMethod,
      // );
      // emit(OrderCreatedSuccess(order: order));
      add(LoadOrders()); // Refresh orders list
    } catch (e) {
      emit(OrderError(message: 'Failed to create order: $e'));
    }
  }
}