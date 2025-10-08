import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = [
      {
        "status": "Submitted",
        "date": DateTime(2025, 7, 14, 1, 6),
        "color": Colors.green
      },
      {
        "status": "Accepted",
        "date": DateTime(2025, 7, 14, 1, 6),
        "color": Colors.green
      },
      {
        "status": "Cancelled",
        "date": DateTime(2025, 7, 21, 1, 34),
        "color": Colors.red
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Tracking"),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        itemCount: tracking.length,
        itemBuilder: (context, index) {
          final step = tracking[index];
          final bool isLast = index == tracking.length - 1;

          // Determine line color — if next step is Cancelled, make line red
          Color lineColor = step["color"] as Color;
          if (!isLast) {
            final nextStep = tracking[index + 1];
            lineColor = nextStep["color"] as Color;
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline dots & lines
              Column(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: step["color"] as Color,
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 50,
                      color: lineColor,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Status & date
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step["status"] as String,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: step["color"] as Color,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat("dd MMM yyyy hh:mm a")
                            .format(step["date"] as DateTime),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
