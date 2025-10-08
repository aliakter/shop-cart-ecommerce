import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop_cart/screens/my_sales/my_sales_screen.dart';
import 'package:shop_cart/screens/review_ratings_screen/gallery_viewer_screen.dart';
import 'package:shop_cart/screens/video_player/video_player_screen.dart';
import 'package:video_player/video_player.dart';

class ReturnRequestDetailsScreen extends StatefulWidget {
  const ReturnRequestDetailsScreen({super.key});

  @override
  State<ReturnRequestDetailsScreen> createState() => _ReturnRequestDetailsScreenState();
}

class _ReturnRequestDetailsScreenState extends State<ReturnRequestDetailsScreen> {
  final reviewTextController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  List<XFile> selectedImages = [];
  XFile? selectedVideo;
  VideoPlayerController? _videoController;

  Future<void> pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(); // Gallery multi-image
      if (images.isNotEmpty) {
        if ((selectedImages.length + images.length) > 4) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("You can only select up to 4 images.")),
          );
          return;
        }
        setState(() {
          selectedImages.addAll(images);
        });
      }
    } catch (e) {
      print("Image pick error: $e");
    }
  }

  Future<void> pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        _videoController?.dispose();
        _videoController = VideoPlayerController.file(File(video.path));
        await _videoController!.initialize();
        setState(() {
          selectedVideo = video;
        });
      }
    } catch (e) {
      print("Video pick error: $e");
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(color: Colors.black),
        elevation: 0,
        title: Text(
          "Return Request",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        // toolbarHeight: 40,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  "assets/images/Tracker-vs-Smartwatch.png",
                  height: 220,
                  width: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Smart Fitness Watch',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹126.33',
                        style: TextStyle(color: Colors.black, fontSize: 16, decoration: TextDecoration.lineThrough),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(width: 8),
                      Text(
                        '₹150.25',
                        style: TextStyle(color: Colors.black, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context, MaterialPageRoute(
                          builder: (context) => MySalesScreen()),
                      );
                    },
                    child: Text(
                      'ORD-2024-002',
                      style: TextStyle(fontSize: 16, color: Colors.green.shade300),
                    ),
                  ),
                  SizedBox(height: 14),
                  Text("Comment", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(
                    "Stay ahead of your fitness goals with the Smart Fitness Watch. "
                        "Designed with a sleek look and lightweight body, this smartwatch "
                        "helps you monitor your health and stay connected on the go.",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  // 🔹 Tabs for Images & Videos
                  DefaultTabController(
                    length: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TabBar(
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Colors.black,
                          tabs: [
                            Tab(text: "Images"),
                            Tab(text: "Videos"),
                          ],
                        ),
                        SizedBox(
                          height: 350,
                          child: TabBarView(
                            children: [
                              // 🔹 Image List (GridView)
                              GridView.builder(
                                padding: EdgeInsets.only(top: 8),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: 10,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => GalleryViewer(
                                              images: "https://cdn.mos.cms.futurecdn.net/v2/t:0,l:0,cw:2000,ch:1125,q:80,w:2000/FkGweMeB7hdPgaSFQdgsfj.jpg",
                                              initialIndex: index,
                                            ),
                                          ),
                                        );
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          "https://cdn.mos.cms.futurecdn.net/v2/t:0,l:0,cw:2000,ch:1125,q:80,w:2000/FkGweMeB7hdPgaSFQdgsfj.jpg",
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                },
                              ),
                              // 🔹 Video List (Thumbnail)
                              GridView.builder(
                                padding: EdgeInsets.only(top: 8),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: 10,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => FullScreenVideoPlayer()),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.black12,
                                        image: DecorationImage(
                                          image: NetworkImage("https://cdn.mos.cms.futurecdn.net/v2/t:0,l:0,cw:2000,ch:1125,q:80,w:2000/FkGweMeB7hdPgaSFQdgsfj.jpg"),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 50),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: Colors.red),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Reject',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Approve',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
