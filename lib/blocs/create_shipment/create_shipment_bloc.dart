import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_event.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_state.dart';

class CreateShipmentBloc extends Bloc<CreateShipmentEvent, CreateShipmentState> {
  CreateShipmentBloc() : super(CreateShipmentState()) {
    on<LoadShipments>(_onLoad);
    on<ToggleSelectAll>(_onToggleAll);
    on<ToggleSelectItem>(_onToggleItem);
    on<UpdateShippingStatus>(_onUpdateStatus);
    on<ShippingProviderStatus>(_onUpdateShippingProvider);
    on<UpdateDateShipped>(_onUpdateDate);
    on<UpdateTrackingNumber>(_onUpdateTracking);
    on<ToggleNotifyCustomer>(_onToggleNotify);
    on<CreateShipmentPressed>(_onCreate);
  }

  void _onLoad(LoadShipments e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(shipments: e.shipments, allSelected: e.shipments.every((s)=>s.selected)));
  }

  void _onToggleAll(ToggleSelectAll e, Emitter<CreateShipmentState> emit) {
    final updated = state.shipments.map((s) => s.copyWith(selected: e.select)).toList();
    emit(state.copyWith(shipments: updated, allSelected: e.select));
  }

  void _onToggleItem(ToggleSelectItem e, Emitter<CreateShipmentState> emit) {
    final updated = state.shipments.map((s) {
      if (s.id == e.shipmentId) return s.copyWith(selected: !s.selected);
      return s;
    }).toList();
    final allSel = updated.isNotEmpty && updated.every((s)=>s.selected);
    emit(state.copyWith(shipments: updated, allSelected: allSel));
  }

  void _onUpdateStatus(UpdateShippingStatus e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(shippingStatus: e.status));
  }

  void _onUpdateShippingProvider(ShippingProviderStatus e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(shippingProvider: e.status));
  }

  void _onUpdateDate(UpdateDateShipped e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(dateShipped: e.date));
  }

  void _onUpdateTracking(UpdateTrackingNumber e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(trackingNumber: e.tracking));
  }

  void _onToggleNotify(ToggleNotifyCustomer e, Emitter<CreateShipmentState> emit) {
    emit(state.copyWith(notifyCustomer: e.notify));
  }

  Future<void> _onCreate(CreateShipmentPressed e, Emitter<CreateShipmentState> emit) async {
    // Here you would call repository/API. For UI demo we simulate delay.
    emit(state.copyWith(creating: true));
    await Future.delayed(Duration(seconds: 1));
    // After creation, you might want to clear selected items or mark shipped.
    final remaining = state.shipments.where((s)=>!s.selected).toList();
    emit(state.copyWith(creating: false, shipments: remaining, allSelected: false));
  }
}
