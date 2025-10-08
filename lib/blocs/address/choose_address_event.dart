import 'package:shop_cart/models/choose_address_request.dart';

abstract class ChooseAddressEvent {}

class ChooseAddressEventAdd extends ChooseAddressEvent {
  final ChooseAddressRequest request;

  ChooseAddressEventAdd(this.request);

  List<Object?> get props => [request];
}

class ChooseAddressUpdate extends ChooseAddressEvent {
  final ChooseAddressRequest request;
  final String updateAddressId;

  ChooseAddressUpdate(this.request, this.updateAddressId);

  List<Object?> get props => [request, updateAddressId];
}

class FetchChooseAddress extends ChooseAddressEvent {}

class DeleteChooseAddress extends ChooseAddressEvent {
  final String addressId;

  DeleteChooseAddress(this.addressId);

  List<Object?> get props => [addressId];
}

