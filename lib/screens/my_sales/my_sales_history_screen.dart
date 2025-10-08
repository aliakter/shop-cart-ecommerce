import 'package:flutter/material.dart';

class MySalesHistoryScreen extends StatelessWidget {
  const MySalesHistoryScreen({super.key});

  Widget _noDataFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.menu, size: 60, color: Colors.black),
          SizedBox(height: 8),
          Text(
            "No Data Found",
            style: TextStyle(color: Colors.black, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Order History", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
      ),
      body: _noDataFound(),
    );
  }
}