import 'package:equatable/equatable.dart';
import '../../models/choose_address_get_response.dart';

abstract class ChooseAddressState extends Equatable {

  @override
  List<Object?> get props => [];
}

class ChooseAddressInitial extends ChooseAddressState {}

class ChooseAddressLoading extends ChooseAddressState {}

class ChooseAddressLoaded extends ChooseAddressState {}

class ChooseAddressFailure extends ChooseAddressState {
  final String error;

  ChooseAddressFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class ChooseAddressUpdateLoading extends ChooseAddressState {}

class ChooseAddressUpdateLoaded extends ChooseAddressState {}

class ChooseAddressUpdateFailure extends ChooseAddressState {
  final String error;

  ChooseAddressUpdateFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class ChooseAddressGetLoading extends ChooseAddressState {}

class ChooseAddressGetLoaded extends ChooseAddressState {
  final List<Address> addresses;

  ChooseAddressGetLoaded({required this.addresses});

  ChooseAddressGetLoaded copyWith({List<Address>? addresses}) {
    return ChooseAddressGetLoaded(
      addresses: addresses ?? this.addresses,
    );
  }

  @override
  List<Object?> get props => [addresses];
}

class ChooseAddressGetFailure extends ChooseAddressState {
  final String error;

  ChooseAddressGetFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class ChooseAddressDeleteLoading extends ChooseAddressState {}

class ChooseAddressDeleteLoaded extends ChooseAddressState {}

class ChooseAddressDeleteFailure extends ChooseAddressState {
  final String error;
  ChooseAddressDeleteFailure(this.error);

  @override
  List<Object?> get props => [error];
}

