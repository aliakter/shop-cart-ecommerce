import 'package:shop_cart/models/create_shipment_model.dart';

class CreateShipmentState {
  final List<CreateShipmentModel> shipments;
  final bool allSelected;
  final String shippingStatus;
  final String shippingProvider;
  final DateTime? dateShipped;
  final String trackingNumber;
  final bool notifyCustomer;
  final bool creating;

  CreateShipmentState({
    this.shipments = const [],
    this.allSelected = false,
    this.shippingStatus = '',
    this.shippingProvider = '',
    this.dateShipped,
    this.trackingNumber = '',
    this.notifyCustomer = true,
    this.creating = false,
  });

  CreateShipmentState copyWith({
    List<CreateShipmentModel>? shipments,
    bool? allSelected,
    String? shippingStatus,
    String? shippingProvider,
    DateTime? dateShipped,
    String? trackingNumber,
    bool? notifyCustomer,
    bool? creating,
  }) {
    return CreateShipmentState(
      shipments: shipments ?? this.shipments,
      allSelected: allSelected ?? this.allSelected,
      shippingStatus: shippingStatus ?? this.shippingStatus,
      shippingProvider: shippingProvider ?? this.shippingProvider,
      dateShipped: dateShipped ?? this.dateShipped,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      notifyCustomer: notifyCustomer ?? this.notifyCustomer,
      creating: creating ?? this.creating,
    );
  }
}
