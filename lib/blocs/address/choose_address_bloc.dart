import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/repositories/choose_address_repository.dart';
import 'choose_address_event.dart';
import 'choose_address_state.dart';

class ChooseAddressBloc extends Bloc<ChooseAddressEvent, ChooseAddressState> {
  final ChooseAddressRepository repository;
  final Set<String> deletingIds = {};
  final Set<String> updatingIds = {};

  ChooseAddressBloc({required this.repository}) : super(ChooseAddressInitial()) {
    on<ChooseAddressEventAdd>((event, emit) async {
      emit(ChooseAddressLoading());
      try {
        await repository.postChooseAddress(event.request);
        emit(ChooseAddressLoaded());
        add(FetchChooseAddress());
      } catch (e) {
        emit(ChooseAddressFailure(e.toString()));
      }
    });
    on<ChooseAddressUpdate>((event, emit) async {
      if (state is ChooseAddressGetLoaded) {
        final currentAddresses = (state as ChooseAddressGetLoaded).addresses;
        // Mark this address as updating
        updatingIds.add(event.updateAddressId);
        // Emit same list to trigger loader on UI
        emit(ChooseAddressGetLoaded(addresses: List.from(currentAddresses)));
        emit(ChooseAddressUpdateLoading());
        try {
          // Call update API
          await repository.updateChooseAddress(event.request, event.updateAddressId);
          // Remove updating flag
          updatingIds.remove(event.updateAddressId);
          // Re-fetch addresses to get latest data
          add(FetchChooseAddress());
          // Emit a separate "success" state to let UI know the update finished
          emit(ChooseAddressUpdateLoaded());
        } catch (e) {
          // Remove updating flag on failure
          updatingIds.remove(event.updateAddressId);
          // Re-emit same list to remove loader
          emit(ChooseAddressGetLoaded(addresses: List.from(currentAddresses)));
          // Emit failure so UI can show error
          emit(ChooseAddressUpdateFailure(e.toString()));
        }
      }
    });
    on<FetchChooseAddress>((event, emit) async {
      emit(ChooseAddressGetLoading());
      try {
        final response = await repository.getChooseAddress();
        emit(ChooseAddressGetLoaded(addresses: response.data));
      } catch (e) {
        emit(ChooseAddressGetFailure(e.toString()));
      }
    });
    on<DeleteChooseAddress>((event, emit) async {
      if (state is ChooseAddressGetLoaded) {
        final currentAddresses = (state as ChooseAddressGetLoaded).addresses;
        // Add deletingId
        deletingIds.add(event.addressId);
        emit(ChooseAddressGetLoaded(addresses: List.from(currentAddresses))); // NEW list instance
        try {
          await repository.deleteChooseAddress(event.addressId);
          deletingIds.remove(event.addressId);
          emit(ChooseAddressGetLoaded(addresses: List.from(currentAddresses))); // NEW list instance
          add(FetchChooseAddress());
        } catch (e) {
          deletingIds.remove(event.addressId);
          emit(ChooseAddressGetLoaded(addresses: List.from(currentAddresses))); // hide loader
          emit(ChooseAddressDeleteFailure(e.toString()));
        }
      }
    });
  }
}
