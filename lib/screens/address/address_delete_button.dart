import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/address/choose_address_bloc.dart';
import 'package:shop_cart/blocs/address/choose_address_event.dart';
import 'package:shop_cart/blocs/address/choose_address_state.dart';

class AddressDeleteButton extends StatelessWidget {
  final String addressId;

  const AddressDeleteButton({super.key, required this.addressId});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChooseAddressBloc>();

    return BlocBuilder<ChooseAddressBloc, ChooseAddressState>(
      buildWhen: (previous, current) => current is ChooseAddressGetLoaded || current is ChooseAddressDeleteFailure,
      builder: (context, state) {
        bool isDeleting = bloc.deletingIds.contains(addressId);

        return IconButton(
          icon: isDeleting
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
          )
              : const Icon(Icons.delete, size: 20),
          onPressed: isDeleting
              ? null
              : () {
            bloc.add(DeleteChooseAddress(addressId));
          },
        );
      },
    );
  }
}
