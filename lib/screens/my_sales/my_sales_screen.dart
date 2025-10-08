import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
import 'package:shop_cart/screens/my_sales/order_item_details_screen.dart';

class Order {
  final String id;
  final String customerName;
  final String email;
  final DateTime dateTime;
  final double total;
  final String address;
  final String status;

  Order({
    required this.id,
    required this.customerName,
    required this.email,
    required this.dateTime,
    required this.total,
    required this.address,
    required this.status,
  });
}

class MySalesScreen extends StatefulWidget {
  const MySalesScreen({super.key});

  @override
  State<MySalesScreen> createState() => _MySalesScreenState();
}

class _MySalesScreenState extends State<MySalesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedBulkActions;
  // selected order IDs
  final Set<String> selectedOrders = {};

  // 👉 Demo data
  final List<Order> orders = [
    Order(
      id: 'ORD-001',
      customerName: 'John Smith',
      email: 'john@example.com',
      dateTime: DateTime(2024, 1, 15, 5, 30),
      total: 159.98,
      address: '123 Main Street, New York',
      status: 'Delivered',
    ),
    Order(
      id: 'ORD-002',
      customerName: 'Sarah Johnson',
      email: 'sarah@example.com',
      dateTime: DateTime(2024, 1, 16, 5, 30),
      total: 54.98,
      address: '456 Oak Avenue, Los Angeles',
      status: 'Shipped',
    ),
    Order(
      id: 'ORD-003',
      customerName: 'Mike Wilson',
      email: 'mike@example.com',
      dateTime: DateTime(2024, 1, 17, 5, 30),
      total: 29.99,
      address: '789 Pine Street, Chicago',
      status: 'Processing',
    ),
    Order(
      id: 'ORD-004',
      customerName: 'Emily Davis',
      email: 'emily@example.com',
      dateTime: DateTime(2024, 1, 18, 5, 30),
      total: 79.98,
      address: '321 Elm Street, Houston',
      status: 'Pending',
    ),
    Order(
      id: 'ORD-005',
      customerName: 'David Brown',
      email: 'david@example.com',
      dateTime: DateTime(2024, 1, 19, 5, 30),
      total: 89.97,
      address: '654 Maple Drive, Phoenix',
      status: 'Failed',
    ),
    Order(
      id: 'ORD-006',
      customerName: 'Lisa Anderson',
      email: 'lisa@example.com',
      dateTime: DateTime(2024, 1, 20, 5, 30),
      total: 129.99,
      address: '987 Cedar Lane, Miami',
      status: 'Refund',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Filter orders by tab
  List<Order> _getOrdersForTab(String tab) {
    if (tab == 'All') return orders;
    return orders.where((o) => o.status == tab).toList();
  }

  // Get count for each tab
  int _getCountForTab(String tab) {
    if (tab == 'All') return orders.length;
    return orders.where((o) => o.status == tab).length;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'Shipped':
        return Colors.blue;
      case 'Processing':
        return Colors.orange;
      case 'Pending':
        return Colors.pink;
      case 'Remaining Shipment':
        return Colors.brown;
      case 'Failed':
        return Colors.red;
      case 'Refund':
        return Colors.purple;
      default:
        return Colors.black;
    }
  }

  final List<String> tabs = [
    'All',
    'Pending',
    'Processing',
    'Remaining Shipment',
    'Shipped',
    'Delivered',
    'Failed',
    'Refund',
  ];

  void _handleBulkAction(String action) {
    // show snackbar message instead of toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "$action generated for ${selectedOrders.length} order(s)!",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    // clear selection
    setState(() {
      selectedOrders.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text("My Sales"),
          bottom: TabBar(
            isScrollable: true,
            padding: EdgeInsets.zero,
            labelPadding: EdgeInsets.symmetric(horizontal: 16),
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            tabs: tabs.map((tab) => Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(tab),
                  const SizedBox(width: 4),
                  Text(
                    "(${_getCountForTab(tab).toString()})",
                    style: const TextStyle(color: Colors.black, fontSize: 13),
                  ),
                ],
              ),
            ))
                .toList(),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (selectedOrders.isNotEmpty) // only show dropdown if any selected
                  SizedBox(
                    height: 44,
                    width: 135,
                    child: CustomDropdown(
                      value: _selectedBulkActions,
                      hint: 'Bulk Actions',
                      items: ['Generate Invoice', 'Packing Slips', 'Shipping Labels'],
                      onChanged: (val) {
                        if (val != null) {
                          _handleBulkAction(val);
                        }
                      },
                    ),
                  ),
                  if (selectedOrders.isNotEmpty) const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.4),
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search, color: Colors.grey),
                          border: InputBorder.none,
                          hintText: "Search by order id or customer name",
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: tabs.map((tab) {
                  final tabOrders = _getOrdersForTab(tab);
                  if (tabOrders.isEmpty) {
                    return const Center(child: Text("No Data Found"));
                  }
                  return ListView.builder(
                    itemCount: tabOrders.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(tabOrders[index]);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final String formattedDate =
    DateFormat('yyyy-MM-dd').format(order.dateTime);
    final String formattedTime =
    DateFormat('hh:mm a').format(order.dateTime);
    final bool isSelected = selectedOrders.contains(order.id);

    return GestureDetector(
      onLongPress: () {
        setState(() {
          if (isSelected) {
            selectedOrders.remove(order.id);
          } else {
            selectedOrders.add(order.id);
          }
        });
      },
      onTap: () {
        Navigator.push(
          context, MaterialPageRoute(
            builder: (context) => OrderItemDetailsScreen()),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.grey.withOpacity(0.1) // highlight color
              : Colors.white, // normal color
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Colors.grey.withOpacity(0.3) // subtle shadow when selected
                  : Colors.grey.withOpacity(0.4), // normal shadow
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
          border: isSelected
              ? Border.all(color: Colors.grey, width: 1) // optional border
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order ID + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.id,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                          fontSize: 12,
                          color: _getStatusColor(order.status),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(order.customerName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 16)),
                  // RMS = Remaining Shipment
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "RMS 01",
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.brown,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("₹${order.total.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w500)),
                  Text(formattedTime),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                      child: Text(order.address,
                          maxLines: 2, style: const TextStyle(fontSize: 16))),
                  const SizedBox(width: 10),
                  Text(formattedDate),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
