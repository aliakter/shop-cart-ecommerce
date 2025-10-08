import 'package:flutter/material.dart';

class GalleryViewer extends StatefulWidget {
  final String? images;
  final int initialIndex;

  const GalleryViewer({super.key, required this.images, this.initialIndex = 0});

  @override
  GalleryViewerState createState() => GalleryViewerState();
}

class GalleryViewerState extends State<GalleryViewer> {
  late PageController _controller;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: SizedBox(
              child: Container(
                margin: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                  color: Colors.grey.shade800,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: InteractiveViewer(
        child: Center(
          child: Image.network(
            "${widget.images}",
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Container(),
          ),
        ),
      ),
    );
  }
}
