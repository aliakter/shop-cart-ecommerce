import 'package:flutter/material.dart';
import 'package:shop_cart/screens/create_shipment/create_shipment_screen.dart';

class OrderItemDetailsScreen extends StatelessWidget {
  const OrderItemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Order#ORD-004"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 14, right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shipments
            Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context, MaterialPageRoute(
                          builder: (context) => CreateShipmentScreen()),
                      );
                    },
                    child: Text(
                      'CREATE NEW SHIPMENT',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 4),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 1,
                      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {},
                    child: Text("RMS 01", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            // General Details
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("General Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Date ", style: TextStyle(fontSize: 16)),
                            Text("10-10-2025", style: TextStyle(fontSize: 16)),
                          ],
                        ),
                        Text("Order Status", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Time ", style: TextStyle(fontSize: 16)),
                            Text("12:30 PM", style: TextStyle(fontSize: 16)),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: EdgeInsets.only(left: 6, right: 6, top: 1, bottom: 1),
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Pending",
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                            SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {},
                              child: Text(
                                'Edit',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Earning From Order ", style: TextStyle(fontSize: 16)),
                        Text("₹73.58", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Customer ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("Emily Davis", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Email ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("emily@example.com", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Phone ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("+1 (555) 456-7890", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text("Billing Address", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Emily adams, 321 Elm Street, Houston, TX 77001, United States"),
                    SizedBox(height: 12),
                    Text("Shipping Address", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Kulara Devis, 321 Elm Street, Houston, TX 77001, United States"),
                  ],
                ),
              ),
            ),
            // Order Items
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/Tracker-vs-Smartwatch.png',
                        height: 104,
                        width: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Smart Fitness Watch",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text("Cost: ₹39.99", style: TextStyle(fontSize: 16)),
                          Text("Qty: 2", style: TextStyle(fontSize: 16)),
                          Text("Total: ₹79.98", style: TextStyle(fontSize: 16)),
                          Text("Tax: ₹6.40", style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "🚚   Free Shipping",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("Cost: ₹0.00", style: TextStyle(fontSize: 16)),
                        Text("Tax: -", style: TextStyle(fontSize: 16)),
                      ],
                    )
                  ],
                ),
              ),
            ),
            // Order Summary
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Discount: ", style: TextStyle(fontSize: 16)),
                        Text("₹0.00", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Coupon Discount: ", style: TextStyle(fontSize: 16)),
                        Text("₹0.00", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Shipping: ", style: TextStyle(fontSize: 16)),
                        Text("₹0.00", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Tax: ", style: TextStyle(fontSize: 16)),
                        Text("₹6.40", style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 4),
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Order Total: ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text("₹86.38", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Order Notes
            Card(
              elevation: 4,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Order Notes", style: TextStyle(fontWeight: FontWeight.bold)),
                    Divider(),
                    Center(child: Text("No notes yet")),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
          ],
        ),
      ),
    );
  }
}
