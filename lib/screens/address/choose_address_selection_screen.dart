import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/screens/address/address_delete_button.dart';
import '../../blocs/address/choose_address_bloc.dart';
import '../../blocs/address/choose_address_event.dart';
import '../../blocs/address/choose_address_state.dart';
import '../../models/choose_address_get_response.dart';
import '../../models/choose_address_request.dart';

class ChooseAddressSelectionScreen extends StatefulWidget {
  final Address? selectedUser;
  final Function(Address)? onSetDefault;
  final Function(Address)? onEdit;
  final Function(Address)? onDelete;

  const ChooseAddressSelectionScreen({
    super.key,
    this.selectedUser,
    this.onSetDefault,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<ChooseAddressSelectionScreen> createState() => _ChooseAddressSelectionScreenState();
}

class _ChooseAddressSelectionScreenState extends State<ChooseAddressSelectionScreen> {
  Address? _selectedUser;
  String? _authToken;

  @override
  void initState() {
    super.initState();
    context.read<ChooseAddressBloc>().add(FetchChooseAddress());
  }

  Future<void> _onRefresh() async {
    context.read<ChooseAddressBloc>().add(FetchChooseAddress());
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Choose Address'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () async {
                  final token = await getAuthToken();
                  if (token == null || token.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please login to add an address")),
                    );
                    return;
                  }
                  _showEditAddressSheet();
                },
                child: const Text(
                  'ADD ADDRESS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 15.0),
            child: Text(
              'Saved Addresses',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
                child: BlocBuilder<ChooseAddressBloc, ChooseAddressState>(
                  builder: (context, state) {
                    if (state is ChooseAddressGetLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is ChooseAddressGetLoaded) {
                      return RefreshIndicator(
                        onRefresh: _onRefresh,
                        child: ListView.builder(
                          itemCount: state.addresses.length,
                          itemBuilder: (context, index) {
                            final addresses = state.addresses[index];
                            final displayAddress = [
                              addresses.address,
                              addresses.email,
                              addresses.city,
                              addresses.state,
                              addresses.pinCode,
                            ].where((e) => e != null && e.isNotEmpty).join(', ');

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: Column(
                                children: [
                                  ListTile(
                                    contentPadding: const EdgeInsets.all(12),
                                    title: Text(
                                      "${addresses.firstName} ${addresses.lastName}",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(addresses.phone),
                                        Text(displayAddress),
                                      ],
                                    ),
                                    trailing: Transform.translate(
                                      offset: const Offset(0, -25),
                                      child: Radio<Address>(
                                        activeColor: Colors.black,
                                        value: addresses,
                                        groupValue: _selectedUser,
                                        onChanged: (value) {
                                          setState(() {
                                            _selectedUser = value;
                                            print("@@@@@@@@@@@ ${_selectedUser}");
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12.0),
                                    child: Row(
                                      children: [
                                        if (_selectedUser == addresses)
                                          SizedBox(
                                            height: 30,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.black,
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 16),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                              onPressed: () {

                                              },
                                              child: const Text(
                                                'DEFAULT',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        const Spacer(),
                                        IconButton(
                                          icon: const Icon(Icons.edit, size: 20),
                                          color: Colors.black,
                                          onPressed: () {
                                            _showEditAddressSheet(addresses);
                                          },
                                        ),
                                        AddressDeleteButton(addressId: addresses.id),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    } else if (state is ChooseAddressGetFailure) {
                      return Center(child: Text(state.error));
                    }
                    return const SizedBox.shrink();
                  },
                ),
            ),
          // CONFIRM BUTTON
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (_selectedUser != null) {
                    Navigator.pop(context, _selectedUser);
                  }
                },
                child: const Text(
                  'CONFIRM',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditAddressSheet([Address? address]) {
    final _formKey = GlobalKey<FormState>();

    final firstNameController = TextEditingController(text: address?.firstName ?? "");
    final lastNameController = TextEditingController(text: address?.lastName ?? "");
    final phoneController = TextEditingController(text: address?.phone ?? "");
    final emailController = TextEditingController(text: address?.email ?? "");
    final pinController = TextEditingController(text: address?.pinCode ?? "");
    final cityController = TextEditingController(text: address?.city ?? "");
    final stateController = TextEditingController(text: address?.state ?? "");
    final addressController = TextEditingController(text: address?.address ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return BlocConsumer<ChooseAddressBloc, ChooseAddressState>(
          listener: (context, state) {
            if (state is ChooseAddressLoaded) {
              Navigator.pop(context);
            } else if (state is ChooseAddressUpdateLoaded) {
              Navigator.pop(context);
            } else if (state is ChooseAddressFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error)),
              );
            }
          },
          builder: (context, state) {
            final isAddLoading  = state is ChooseAddressLoading;
            final isEditLoading = state is ChooseAddressUpdateLoading;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          height: 4,
                          width: 40,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const Text(
                        "Edit Address",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      // First & Last Name Row
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: TextFormField(
                                controller: firstNameController,
                                decoration: buildInputDecoration("First name"),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'First name is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: TextFormField(
                                controller: lastNameController,
                                decoration: buildInputDecoration("Last name"),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Last name is required';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Other fields
                      TextFormField(
                        controller: pinController,
                        decoration: buildInputDecoration("Pin Code"),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Pin code is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: cityController,
                        decoration: buildInputDecoration("City"),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'City is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: stateController,
                        decoration: buildInputDecoration("State"),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'State is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: addressController,
                        maxLines: 2,
                        decoration: buildInputDecoration("Address"),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Address is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      // Phone with +91
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: buildInputDecoration("Phone number").copyWith(
                                prefixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(width: 8),
                                    Image.asset(
                                      'assets/images/india.png',
                                      height: 20,
                                      width: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    const Text("+91", style: TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Phone number is required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: buildInputDecoration("Email (Optional)"),
                      ),
                      const SizedBox(height: 16),
                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: isAddLoading || isEditLoading ? null : () {
                            if (_formKey.currentState!.validate()) {
                              final phoneInput = phoneController.text.trim();
                              final formattedPhone = phoneInput.startsWith('+') ? phoneInput : '+91$phoneInput';
                              // Optional: E.164 validation
                              if (!RegExp(r'^\+\d{10,15}$').hasMatch(formattedPhone)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Phone number must be in +[country code][number] format")),
                                );
                                return;
                              }

                              final request = ChooseAddressRequest(
                                firstName: firstNameController.text,
                                lastName: lastNameController.text,
                                phone: formattedPhone,
                                email: emailController.text,
                                pinCode: pinController.text,
                                city: cityController.text,
                                state: stateController.text,
                                address: addressController.text,
                              );

                              if (address?.id != null && address!.id.isNotEmpty) {
                                // Editing existing address
                                context.read<ChooseAddressBloc>().add(ChooseAddressUpdate(request, address.id));
                              } else {
                                // Adding new address
                                context.read<ChooseAddressBloc>().add(ChooseAddressEventAdd(request));
                              }
                            }
                          },
                          child: (isAddLoading || isEditLoading)
                              ? const SizedBox(height: 20, width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2))
                              : Text(
                            address?.id != null && address!.id.isNotEmpty ? "Update address" : "Save address",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            );
          });
      },
    );
  }

  InputDecoration buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
