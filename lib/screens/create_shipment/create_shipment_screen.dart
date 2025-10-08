import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_bloc.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_state.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
import 'package:shop_cart/screens/create_shipment/shipment_screen.dart';
import '../../blocs/create_shipment/create_shipment_event.dart';
import '../../models/create_shipment_model.dart';

class CreateShipmentScreen extends StatelessWidget {
  const CreateShipmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = CreateShipmentBloc();
        // sample data (use real data in your app)
        final samples = [
          CreateShipmentModel(id: 'p1', title: 'Siroski Saree A104', qty: 1, imageUrl: 'https://picsum.photos/80?1'),
          CreateShipmentModel(id: 'p2', title: 'Kashvi Kurti B210', qty: 1, imageUrl: 'https://picsum.photos/80?2'),
          CreateShipmentModel(id: 'p3', title: 'Anvi Lehenga C315', qty: 1, imageUrl: 'https://picsum.photos/80?3'),
        ];
        bloc.add(LoadShipments(samples));
        return bloc;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text('Shipments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, top: 4, bottom: 20),
            child: Card(
              elevation: 4,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    // header with Select all
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Shipments', style: TextStyle(fontWeight: FontWeight.bold)),
                        BlocBuilder<CreateShipmentBloc, CreateShipmentState>(builder: (context, state) {
                          return Row(
                            children: [
                              Checkbox(
                                value: state.allSelected && state.shipments.isNotEmpty,
                                onChanged: (v) {
                                  context.read<CreateShipmentBloc>().add(ToggleSelectAll(v ?? false));
                                },
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // 👈 eta dile gap kombe
                                visualDensity: VisualDensity.compact,
                              ),
                              SizedBox(width: 8),
                              Text('Select all (0/${state.shipments.length})', style: TextStyle(color: Colors.grey.shade900)),
                            ],
                          );
                        }),
                      ],
                    ),
                    Divider(),
                    // list
                    SizedBox(
                      height: 265,
                      width: double.infinity,
                      child: BlocBuilder<CreateShipmentBloc, CreateShipmentState>(builder: (context, state) {
                        if (state.shipments.isEmpty) {
                          return Center(child: Text('No shipments'));
                        }
                        return ListView.builder(
                          itemCount: state.shipments.length,
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            final s = state.shipments[index];
                            return Column(
                              children: [
                                GestureDetector(
                                  onTap: () => context.read<CreateShipmentBloc>().add(ToggleSelectItem(s.id)),
                                  child: ShipmentTile(
                                    shipment: s,
                                    onChanged: (_) => context.read<CreateShipmentBloc>().add(ToggleSelectItem(s.id)),
                                  ),
                                ),
                                SizedBox(height: 10),
                              ],
                            );
                          },
                        );
                      }),
                    ),
                    Divider(),
                    _BottomForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomForm extends StatefulWidget {
  @override
  State<_BottomForm> createState() => _BottomFormState();
}

class _BottomFormState extends State<_BottomForm> {
  final _trackingCtrl = TextEditingController();
  final _providerName = TextEditingController();
  final _trackingUrl = TextEditingController();
  final statuses = [
    'Select', 'Delivered', 'Cancelled', 'Processing',
    'Ready for pickup', 'Pickedup', 'On the way'
  ];

  final shippingProvider = ['Other', 'UPS', 'FedEx', 'USPS', 'DHL'];

  @override
  void dispose() {
    _trackingCtrl.dispose();
    _trackingUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateShipmentBloc, CreateShipmentState>(builder: (context, state) {
      _trackingCtrl.text = state.trackingNumber;
      return Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 6),
            Text('Shipping Status', style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            CustomDropdown(
              value: state.shippingStatus.isEmpty ? 'Select' : state.shippingStatus,
              items: statuses,
              hint: 'Select',
              onChanged: (v) {
                if (v == null) return;
                context.read<CreateShipmentBloc>().add(UpdateShippingStatus(v));
              },
            ),
            SizedBox(height: 16),
            Text('Tracking Information', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text("Shipping Provider", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text("Select Date", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomDropdown(
                    value: state.shippingProvider.isEmpty ? 'Other' : state.shippingProvider,
                    items: shippingProvider,
                    hint: 'Other',
                    onChanged: (v) {
                      if (v == null) return;
                      context.read<CreateShipmentBloc>().add(ShippingProviderStatus(v));
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: state.dateShipped ?? now,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      context.read<CreateShipmentBloc>().add(UpdateDateShipped(picked));
                    },
                    child: AbsorbPointer(
                      child: TextFormField(
                        decoration: InputDecoration(
                          hintText: state.dateShipped == null ? 'dd-mm-yyyy' : DateFormat('dd-MM-yyyy').format(state.dateShipped!),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.blue, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text("Provider Name", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            SizedBox(height: 4),
            _buildTextField(
              _providerName,
              'Provider Name',
              isRequired: true,
            ),

            Text("Tracking Number", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            SizedBox(height: 4),
            _buildTextField(
              _trackingCtrl,
              'Tracking Number',
              isRequired: true,
              onChanged: (v) => context.read<CreateShipmentBloc>().add(UpdateTrackingNumber(v)),
            ),
            Text("Tracking URL", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            SizedBox(height: 4),
            _buildTextField(
              _trackingUrl,
              'Tracking URL',
              isRequired: true,
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: state.shipments.any((s)=>s.selected) && !state.creating
                        // ? () => context.read<CreateShipmentBloc>().add(CreateShipmentPressed())
                        ? () {
                      Navigator.push(
                        context, MaterialPageRoute(
                          builder: (context) => ShipmentScreen()),
                      );
                    }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.shipments.any((s) => s.selected)
                          ? Colors.black // ✅ active color
                          : Colors.grey.shade400, // ❌ disabled color
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade400,
                    ),
                    child: state.creating
                        ? SizedBox(height:16, width:16, child:CircularProgressIndicator(strokeWidth:2, color: Colors.white))
                        : Text('Create Shipment (${state.shipments.where((s)=>s.selected).length} selected)'),
                  ),
                ),
                SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    // cancel: unselect all
                    context.read<CreateShipmentBloc>().add(ToggleSelectAll(false));
                  },
                  child: Text('Cancel'),
                )
              ],
            )
          ],
        ),
      );
    });
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hintText, {
        bool isRequired = false,
        int maxLines = 1,
        TextInputType? keyboardType,
        bool isSelectable = false,
        VoidCallback? onTap,
        Function(String)? onChanged,
      }) {
    final borderColor = Colors.grey;
    final cursorColor = Colors.black;
    // enable two lines for long category paths
    final needsMultiLine = isSelectable && hintText.contains('Category') && controller.text.length > 30;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: isSelectable
            ? () {
          FocusScope.of(context).unfocus();
          onTap?.call();
        }
            : null,
        child: IgnorePointer(
          ignoring: isSelectable,
          child: TextFormField(
            onChanged: onChanged,
            controller: controller,
            cursorColor: cursorColor,
            maxLines: needsMultiLine ? 2 : maxLines,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[500]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              filled: true,
              fillColor: isSelectable ? Colors.grey[50] : Colors.white,
              suffixIcon: isSelectable ? Icon(Icons.chevron_right, color: Colors.grey[600]) : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            keyboardType: keyboardType,
            validator: isRequired
                ? (value) {
              if (value == null || value.isEmpty) {
                return 'This field is required';
              }
              return null;
            }
                : null,
            readOnly: isSelectable,
            style: const TextStyle(color: Colors.black, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}

class ShipmentTile extends StatelessWidget {
  final CreateShipmentModel shipment;
  final ValueChanged<bool?> onChanged;

  const ShipmentTile({super.key, required this.shipment, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: shipment.selected,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(width: 6),
        Container(
          height: 80,
          width: 70,
          margin: EdgeInsets.only(right: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Colors.grey[200]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(shipment.imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___)=>Icon(Icons.image)),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shipment.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Text('Qty: ', style: TextStyle(color: Colors.black)),
                Text('${shipment.qty}', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        )
      ],
    );
  }
}
