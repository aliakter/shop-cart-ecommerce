import 'package:flutter/material.dart';

class TrackingTwoScreen extends StatelessWidget {
  const TrackingTwoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(color: Colors.black),
        elevation: 0,
        title: Text(
          "Tracking",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tracking Number", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18)),
            SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(left: 8, right: 8, top: 10, bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey, width: 1)
              ),
              child: Text("4387569302", style: TextStyle(fontSize: 16)),
            ),
            SizedBox(height: 12),
            Text("Tracking URL", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18)),
            SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(left: 8, right: 8, top: 10, bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey, width: 1)
              ),
              child: Text(
                "https://www.google.com",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue,
                ),
              ),
            ),
            SizedBox(height: 12),
            Text("Shipping Provider", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18)),
            SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(left: 8, right: 8, top: 10, bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey, width: 1)
              ),
              child: Text("FedEx", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
