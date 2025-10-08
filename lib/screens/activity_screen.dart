import 'package:flutter/material.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String selectedTab = "Following";

  final followingData = [
    "@pk993 started following @pradeeppo934",
    "@pk993 liked post @pradeeppo934",
    "@pk993 started following @walmart",
    "@pk993 started following @panterasonia",
    "@pk993 started following @mateusz525",
    "@pk993 started following @tenniscourtstore930",
    "@pk993 liked post @czytnikiebookow931",
    "@pk993 started following @adampaw",
    "@pk993 liked post @adampaw",
    "@pk993 started following @virat769",
  ];

  final shoppingData = [
    {
      "title": "Product Ordered",
      "desc":
          "Your order MID-0000003985 has been submitted. Thank you for using SOLD!!",
      "time": "23 hours ago",
      "image": null,
    },
    {
      "title": "SOLD!",
      "desc":
          "Manager has cancelled the order no POID-0000004166 with reason.",
      "time": "23 days ago",
      "image": "assets/images/samsung.jpeg", // sample image
    },
    {
      "title": "Product Ordered",
      "desc":
          "Your order MID-0000003889 has been submitted. Thank you for using SOLD!!",
      "time": "30 days ago",
      "image": null,
    },
  ];

  Widget _buildFollowing() {
    return ListView.builder(
      itemCount: followingData.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=$index"),
          ),
          title: Text(
            followingData[index],
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: const Text("2 months ago"),
        );
      },
    );
  }

  Widget _buildYou() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.notifications_none, size: 40, color: Colors.black),
          SizedBox(height: 8),
          Text("There is no follow activity.",
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

Widget _buildShopping() {
  return ListView.builder(
    itemCount: shoppingData.length,
    itemBuilder: (context, index) {
      final item = shoppingData[index];
      return Padding(
       padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side: Text details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
    Container(
      width: 8, // dot size
      height: 8,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
    ),
    const SizedBox(width: 6), // space between dot and text
    Expanded(
      child: Text(
        item["title"]!,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  ],
)
,
                      const SizedBox(height: 4),
                      Text(item["desc"]!,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.black87)),
                      const SizedBox(height: 6),
                      Text(item["time"]!,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                    
                // Right side: Image (if exists)
                if (item["image"] != null) ...[
                  const SizedBox(width: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      item["image"]!,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
             const SizedBox(height: 16),
            // Divider between items (skip after last)
            if (index < shoppingData.length - 1)
              const Divider(height: 1, color: Colors.grey),
          ],
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text("Activity",style: TextStyle(fontWeight: FontWeight.bold),),
          centerTitle: true,
          bottom: TabBar(
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black54,
            indicatorColor: Colors.black,
            onTap: (index) {
              setState(() {
                selectedTab = ["Following", "You", "Shopping"][index];
              });
            },
            tabs: [
              Tab(child: Text("Following", style: TextStyle(fontWeight: selectedTab == "Following" ? FontWeight.bold : FontWeight.normal))),
              Tab(child: Text("You", style: TextStyle(fontWeight: selectedTab == "You" ? FontWeight.bold : FontWeight.normal))),
              Tab(child: Text("Shopping", style: TextStyle(fontWeight: selectedTab == "Shopping" ? FontWeight.bold : FontWeight.normal))),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFollowing(),
            _buildYou(),
            _buildShopping(),
          ],
        ),
      ),
    );
  }
}
