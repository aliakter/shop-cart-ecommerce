import 'package:flutter/material.dart';
import 'package:shop_cart/screens/review_ratings_screen/gallery_viewer_screen.dart';

class PhotosGridPage extends StatefulWidget {
  final List<String> images;

  const PhotosGridPage({super.key, required this.images});

  @override
  PhotosGridPageState createState() => PhotosGridPageState();
}


class PhotosGridPageState extends State<PhotosGridPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Customer Photos & Videos', style: TextStyle(color: Colors.black87)),
        elevation: 0,
        leading: BackButton(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      minimumSize: const Size(0, 40),
                      // tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {},
                    child: const Text('Photos', style: TextStyle(color: Colors.black),),
                  ),
                  SizedBox(width: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      side: BorderSide(color: Colors.grey.shade500),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      minimumSize: const Size(0, 40),
                      // tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {},
                    child: const Text('Videos', style: TextStyle(color: Colors.black),),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.95),
                itemCount: widget.images.length,
                itemBuilder: (context, index) {
                  final url = widget.images[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GalleryViewer(images: widget.images[index]),
                        ),
                      );
                    },
                    child: _gridImage(url),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gridImage(String url) => ClipRRect(child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey[200])));

  void _openFullscreen(int index) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GalleryViewer(images: "${widget.images}", initialIndex: index)));
  }
}