import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_bloc.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_state.dart';
import '../../blocs/create_shipment/create_shipment_event.dart';

class ShipmentScreen extends StatefulWidget {
  const ShipmentScreen({super.key});

  @override
  State<ShipmentScreen> createState() => _ShipmentScreenState();
}

class _ShipmentScreenState extends State<ShipmentScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shipments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 12, top: 4, bottom: 20),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Shipments', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  Divider(),
                  Align(
                    alignment: Alignment.topRight,
                    child: Text('Remaining Shipments (1)', style: TextStyle(fontSize: 14, color: Colors.black)),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: Icon(Icons.keyboard_arrow_down_rounded),
                            ),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Shipment #ship-01", style: TextStyle(fontWeight: FontWeight.w600)),
                                SizedBox(height: 2),
                                Text("Tracking: TRK987654321"),
                                SizedBox(height: 2),
                                Text("Date: 1/17/2025"),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.local_shipping_outlined, color: Colors.blue.shade500, size: 18),
                            SizedBox(width: 6),
                            Text('Shipped', style: TextStyle(fontSize: 14, color: Colors.blue.shade500),),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: Icon(Icons.keyboard_arrow_down_rounded),
                            ),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Shipment #ship-01", style: TextStyle(fontWeight: FontWeight.w600)),
                                SizedBox(height: 2),
                                Text("Tracking: TRK987654321"),
                                SizedBox(height: 2),
                                Text("Date: 1/17/2025"),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.local_shipping_outlined, color: Colors.blue.shade500, size: 18),
                            SizedBox(width: 6),
                            Text('Shipped', style: TextStyle(fontSize: 14, color: Colors.blue.shade500),),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}