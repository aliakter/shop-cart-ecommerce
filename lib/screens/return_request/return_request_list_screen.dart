import 'package:flutter/material.dart';
import 'package:shop_cart/screens/return_request/return_request_details_screen.dart';

class ReturnRequestListScreen extends StatefulWidget {
  const ReturnRequestListScreen({super.key});

  @override
  State<ReturnRequestListScreen> createState() => _ReturnRequestListScreenState();
}

class _ReturnRequestListScreenState extends State<ReturnRequestListScreen> {
  @override
  Widget build(BuildContext context) {
    // demo data
    final requests = [
      {
        "productName": "Wireless Bluetooth Headphones",
        "orderId": "ORD-2024-001",
        "price": "₹129.99",
        "disPrice": "₹109.69",
        "reason": "Product not as described",
        "image": "Bluetooth_Headphone.jpeg",
        "status": "Pending",
        "date": "15/01/2024, 10:30",
      },
      {
        "productName": "Smart Fitness Watch",
        "orderId": "ORD-2024-002",
        "price": "₹299.98",
        "disPrice": "₹239.44",
        "reason": "Wrong size received",
        "image": "Tracker-vs-Smartwatch.png",
        "status": "Approved",
        "date": "16/01/2024, 14:15",
      },
      {
        "productName": "Gaming Mouse",
        "orderId": "ORD-2024-003",
        "price": "₹199.00",
        "disPrice": "₹139.50",
        "reason": "Defective item",
        "image": "Gaming_mouse.png",
        "status": "Rejected",
        "date": "17/01/2024, 11:20",
      },
      {
        "productName": "T-shirt and Pant",
        "orderId": "ORD-2024-004",
        "price": "₹489.40",
        "disPrice": "₹369.50",
        "reason": "Better",
        "image": "shirt.webp",
        "status": "Rejected",
        "date": "17/01/2024, 11:20",
      },
      {
        "productName": "T-shirt and Pant",
        "orderId": "ORD-2024-004",
        "price": "₹489.40",
        "disPrice": "₹369.50",
        "reason": "Better",
        "image": "shirt.webp",
        "status": "Rejected",
        "date": "17/01/2024, 11:20",
      },
    ];

    final allCount = requests.length;
    final pendingCount = requests.where((e) => e["status"] == "Pending").length;
    final approvedCount = requests.where((e) => e["status"] == "Approved").length;
    final rejectedCount = requests.where((e) => e["status"] == "Rejected").length;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text("Return Request"),
          bottom: TabBar(
            labelPadding: EdgeInsets.zero,
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: "All ($allCount)"),
              Tab(text: "Pending ($pendingCount)"),
              Tab(text: "Approved ($approvedCount)"),
              Tab(text: "Rejected ($rejectedCount)"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RequestList(status: "All", requests: requests),
            RequestList(status: "Pending", requests: requests),
            RequestList(status: "Approved", requests: requests),
            RequestList(status: "Rejected", requests: requests),
          ],
        ),
      ),
    );
  }
}

class RequestList extends StatelessWidget {
  final String status;
  final List<Map<String, dynamic>> requests;
  const RequestList({super.key, required this.status, required this.requests});

  @override
  Widget build(BuildContext context) {
    // filter data if not "All"
    final filtered = status == "All"
        ? requests
        : requests.where((r) => r["status"] == status).toList();

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        final dateTimeParts = item["date"].toString().split(", ");
        final onlyDate = dateTimeParts[0]; // 15/01/2024
        final onlyTime = dateTimeParts.length > 1 ? dateTimeParts[1] : "";
        return Column(
          children: [
            SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context, MaterialPageRoute(
                    builder: (context) => ReturnRequestDetailsScreen()),
                );
              },
              child: Container(
                height: 143,
                width: double.infinity,
                padding: EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3), // Shadow color
                      spreadRadius: 2,                     // Spread of the shadow
                      blurRadius: 5,                       // Blur effect
                      offset: Offset(0, 3),                // Shadow position (x, y)
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        "assets/images/${item["image"]}",
                        height: 123,
                        width: 110,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item["productName"]} ${item["productName"]}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${item["price"]}',
                                    style: TextStyle(color: Colors.black, fontSize: 16, decoration: TextDecoration.lineThrough),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    '${item["disPrice"]}',
                                    style: TextStyle(color: Colors.black, fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              Icon(Icons.arrow_forward_ios_rounded, size: 16),
                            ],
                          ),
                          Text(
                            '${item["orderId"]}',
                            style: TextStyle(fontSize: 16),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(item["status"].toString()).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item["status"].toString(),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: _getStatusColor(item["status"].toString()),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(onlyTime, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                  SizedBox(width: 8),
                                  Text(onlyDate, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Approved":
        return Colors.green;
      case "Rejected":
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }
}
