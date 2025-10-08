import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/order/order_state.dart';
import 'package:shop_cart/models/order.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/orders/return_request_screen.dart';
import 'package:shop_cart/screens/orders/tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/order/order_event.dart';
import 'package:shop_cart/models/order.dart';
import 'package:shop_cart/screens/orders/tracking_screen.dart';
import 'package:shop_cart/screens/orders/tracking_two_screen.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  final String? productId; // Null means show all products
  final bool showAllProducts;

  const OrderDetailsScreen({
    super.key, 
    required this.orderId,
    this.productId,
    this.showAllProducts = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderBloc(
        orderRepository: context.read<OrderBloc>().orderRepository,
      )..add(LoadOrderDetails(orderId)),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: AppBar(
            automaticallyImplyLeading: false,
            elevation: 0,
            backgroundColor: Colors.white,
            titleSpacing: 0,
            title: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                Text("Order Id: $orderId",
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
              ],
            ),
          ),
        ),
        body: BlocBuilder<OrderBloc, OrderState>(
          builder: (context, state) {
            // if (state is OrderDetailsLoaded && state.order.id == orderId) {
            //   final order = state.order;
            //   final productsToShow = showAllProducts
            //       ? order.items
            //       : order.items.where((item) => item.name == productId).toList();

              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // const SizedBox(height: 12),
                  // Products
                  // ...productsToShow.map((item) =>
                      _buildProductCard(),
                  // ),
                  
                  // Only show tracking and full details if showing all products
                  // if (!showAllProducts) ...[
                  //   const SizedBox(height: 12),
                    _buildTrackShipmentSection(context),
                     // ] ,
                    // const SizedBox(height: 12),
                    _buildAddressSection("Delivery Address"),
                    _buildAddressSection("Billing Address"),
                    const SizedBox(height: 12),
                    _buildPriceSection(),
                    const SizedBox(height: 12),
                    _buildPaymentSection(context),
                    const SizedBox(height: 12),
                 
                ],
              );
            // }
            // return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  
  // Modified price section to handle filtered products
  Widget _buildPriceSection() {
    // final subtotal = productsToShow.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
    // final savings = productsToShow.fold(0.0, (sum, item) => sum + ((item.oldPrice ?? item.price) - item.price) * item.quantity);
    
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Details',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Divider(),
          _priceRow("Total Before Tax", 200.00),
          _priceRow("Offer Discount", -5.00, color: Colors.grey),
          _priceRow("Shipping Fee", 0.00),
          const Divider(),
          _priceRow("Grand Total", 195.00, isBold: true),
          _priceRow("Savings", -100.00, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildProductCard() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset('assets/images/men.jpg',
                width: 70, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Fabrilife Mens Premium T-shirt",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("₹ 1200",
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(_buildAttributes(),
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text("Sold by: Seller A",
                      style: const TextStyle(fontSize: 12)),
                ]),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackShipmentSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Track Shipment',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TrackingTwoScreen(),
                        ),
                      );
                    },
                    child: Text(
                      // _statusText(order.status),
                      _statusText(OrderStatus.pendingAccept),
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    // DateFormat('dd MMM yyyy hh:mm a').format(order.date),
                    "15-10-2025 02:56 PM",
                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TrackingScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.chevron_right, color: Colors.grey),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(String title, ) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("Abit Rahman",
                style: const TextStyle(fontWeight: FontWeight.w500)),
            Text("213 Mountview, Circle House, Mumbai"),
            Text('Phone: +9145425245', style: const TextStyle(color: Colors.black)),
          ]),
    );
  }


  Widget _priceRow(
    String label,
    double value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : null,
              color: color,
            ),
          ),
          Text(
            "₹ ${value >= 0 ? '' : '-'}${value.abs().toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : null,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Cash on Delivery", style: const TextStyle(fontWeight: FontWeight.w500)),
              Text('₹ 195.00')
            ],
          ),
          const SizedBox(height: 16),
          // GestureDetector(
          //   onTap: () {
          //     context.read<OrderBloc>().add(CancelOrder(order.id));
          //   },
          //   child: const Text('Cancel Order',
          //       style: TextStyle(color: Colors.blue)),
          // ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ReturnRequestScreen(),
                ),
              );
            },
            child: const Text('Return this item',
                style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingAccept:
        return "Pending Accept";
      case OrderStatus.cancelled:
        return "Cancelled";
      default:
        return status.toString().split('.').last;
    }
  }

  String _buildAttributes() {
    List<String> attrs = [];
    // if (item.color.isNotEmpty)
      attrs.add("Color: Green");
    // if (item.size.isNotEmpty)
      attrs.add("Size: L");
    return attrs.join(" · ");
  }
}
/*class OrderDetailsScreen extends StatelessWidget {
  final Order order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.white,
          titleSpacing: 0,
          title: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              IconButton(
                icon: const Icon(Icons.home_outlined, color: Colors.black),
                onPressed: () {},
              ),
               Text("Order Id: ${order.id}",
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16,)),
            ],
          ),
        ),
      ),
       body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const SizedBox(height: 12),
          // Products
          ...order.items.map((item) => _buildProductCard(item)),
           const SizedBox(height: 12),
    // Track Shipment
    _buildTrackShipmentSection(context),
          const SizedBox(height: 12),
          // Addresses
          _buildAddressSection("Delivery Address", order.deliveryAddress),
          _buildAddressSection("Billing Address", order.billingAddress),
          const SizedBox(height: 12),
          // Price Breakdown
          _buildPriceSection(),
          const SizedBox(height: 12),
          // Payment Method
          _buildPaymentSection(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildProductCard(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(item.imageUrl,
                width: 60, height: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                     Text("₹ ${item.price.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 12)),
                       const SizedBox(height: 2),
                  Text(_buildAttributes(item),
                      style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 6),
                     Text("Sold by:  ${item.seller}",
                      style: const TextStyle(fontSize: 12)),
               
                ]),
          ),
        ],
      ),
    );
  }

Widget _buildTrackShipmentSection(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Track Shipment',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _statusText(order.status),
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMM yyyy hh:mm a').format(order.date),
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TrackingScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.chevron_right, color: Colors.grey),
            )
          ],
        ),
      ],
    ),
  );
}

  Widget _buildAddressSection(String title, dynamic user) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(user.firstName + " " + user.lastName,
                style: const TextStyle(fontWeight: FontWeight.w500) ),
            Text(user.address,  ),
           // Text("${user.city}, ${user.pinCode}"),
            Text('Phone: ${user.phone}', style: const TextStyle(color: Colors.grey) ),
          ]),
    );
  }

  Widget _buildPriceSection() {
  return Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Price Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        const Divider(),
        _priceRow("Total Before Tax", order.totalBeforeTax),
        _priceRow("Offer Discount", -order.offerDiscount, color: Colors.grey),
        _priceRow("Shipping Fee", order.shippingFee),
        const Divider(),
        _priceRow("Grand Total", order.grandTotal, isBold: true),
        _priceRow("Savings", -order.savings, color: Colors.grey),
      ],
    ),
  );
}

Widget _priceRow(
  String label,
  double value, {
  bool isBold = false,
  Color? color,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : null,
            color: color,
          ),
        ),
        Text(
          "₹ ${value >= 0 ? '' : '-'}${value.abs().toStringAsFixed(2)}",
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : null,
            color: color,
          ),
        ),
      ],
    ),
  );
}

  Widget _buildPaymentSection() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            const Text(
              'Payment Method',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
             
              Text(order.paymentMethod, style: TextStyle(fontWeight: FontWeight.w500),),
              Text('₹ 172')
            ],
          ),
           SizedBox(height: 16),
            Text('Cancel Order',
              style: TextStyle(color: Colors.blue)),
        ],
      ),
    );
  }

  
  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingAccept:
        return "Pending Accept";
      case OrderStatus.cancelled:
        return "Cancelled";
      default:
        return status.name;
    }
  }

  String _buildAttributes(OrderItem item) {
    List<String> attrs = [];
    if (item.color.isNotEmpty) attrs.add("Color: ${item.color}");
    if (item.size.isNotEmpty) attrs.add("Size: ${item.size}");
    return attrs.join(" · ");
  }
}
*/