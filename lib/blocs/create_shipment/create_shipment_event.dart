import 'package:shop_cart/models/create_shipment_model.dart';

abstract class CreateShipmentEvent {}

class LoadShipments extends CreateShipmentEvent {
  final List<CreateShipmentModel> shipments;
  LoadShipments(this.shipments);
}

class ToggleSelectAll extends CreateShipmentEvent {
  final bool select;
  ToggleSelectAll(this.select);
}

class ToggleSelectItem extends CreateShipmentEvent {
  final String shipmentId;
  ToggleSelectItem(this.shipmentId);
}

class UpdateShippingStatus extends CreateShipmentEvent {
  final String status;
  UpdateShippingStatus(this.status);
}

class ShippingProviderStatus extends CreateShipmentEvent {
  final String status;
  ShippingProviderStatus(this.status);
}

class UpdateDateShipped extends CreateShipmentEvent {
  final DateTime? date;
  UpdateDateShipped(this.date);
}

class UpdateTrackingNumber extends CreateShipmentEvent {
  final String tracking;
  UpdateTrackingNumber(this.tracking);
}

class ToggleNotifyCustomer extends CreateShipmentEvent {
  final bool notify;
  ToggleNotifyCustomer(this.notify);
}

class CreateShipmentPressed extends CreateShipmentEvent {}
