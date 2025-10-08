import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/chat/chat_details_event.dart';
import 'package:shop_cart/blocs/chat/chat_details_state.dart';

class ChatDetailsBloc extends Bloc<ChatDetailsEvent, QuantityState> {
  ChatDetailsBloc() : super(QuantityState(quantities: {})) {
    on<IncrementQuantity>((event, emit) {
      final newQuantities = Map<int, int>.from(state.quantities);
      newQuantities[event.index] = (newQuantities[event.index] ?? 1) + 1;
      emit(QuantityState(quantities: newQuantities));
    });

    on<DecrementQuantity>((event, emit) {
      final newQuantities = Map<int, int>.from(state.quantities);
      final currentQuantity = newQuantities[event.index] ?? 1;
      if (currentQuantity > 1) {
        newQuantities[event.index] = currentQuantity - 1;
        emit(QuantityState(quantities: newQuantities));
      }
    });
  }
}
