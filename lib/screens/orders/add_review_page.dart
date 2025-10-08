import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop_cart/blocs/review_rating/review_rating_bloc.dart';
import 'package:shop_cart/blocs/review_rating/review_rating_event.dart';
import 'package:shop_cart/blocs/review_rating/review_rating_state.dart';
import 'package:shop_cart/models/review_request_model.dart';
import 'package:shop_cart/screens/orders/thank_you_screen.dart';
import 'package:video_player/video_player.dart';

class AddReviewPage extends StatefulWidget {
  const AddReviewPage({super.key});

  @override
  State<AddReviewPage> createState() => _AddReviewPageState();
}

class _AddReviewPageState extends State<AddReviewPage> {
  final reviewTextController = TextEditingController();
  late double ratingValue = 0.0;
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
          'Add Photos & Write Review',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        centerTitle: false,
      ),
      body: BlocBuilder<ReviewRatingBloc, ReviewRatingState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Divider(
                  height: 1,
                  color: Colors.grey.shade200,
                ),
                // Product Info
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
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
                          "assets/images/men.jpg",
                          height: 100,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Roadster',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          Text(
                            'The Roadster Life Co. Pure Cotton Striped...',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          RatingBar.builder(
                            initialRating: 0.0,
                            minRating: 0.5,
                            direction: Axis.horizontal,
                            allowHalfRating: true, // ✅ Half star support
                            itemCount: 5,
                            itemSize: 22,
                            itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                            itemBuilder: (context, _) => const Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            onRatingUpdate: (rating) {
                              setState(() {
                                ratingValue = rating;
                              });
                            },
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Loved It!',
                            style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10),
                      // Photos & Video Section
                      Text("Photos & Video", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 6),
                      Text(
                        "Capture and add your product experiences with photos or videos!",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          if (selectedImages.isNotEmpty)
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: selectedImages.map((image) {
                                return Stack(
                                  alignment: Alignment.topRight,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(image.path),
                                        height: 80,
                                        width: 80,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedImages.remove(image);
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.close, color: Colors.white, size: 18),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          if (selectedImages.isEmpty)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: pickImages,
                                icon: Icon(Icons.camera_alt),
                                label: Text("Add photos\n(Up to 4)", textAlign: TextAlign.center),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 6),
                                  side: BorderSide(color: Colors.grey),
                                ),
                              ),
                            ),
                          SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: pickVideo,
                              icon: Icon(Icons.videocam),
                              label: Text("Add a video\n[1 min | 200 mb]", textAlign: TextAlign.center),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                side: BorderSide(color: Colors.grey),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      // Review Text Field
                      Text("Review Text", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 6),
                      TextFormField(
                        maxLines: 4,
                        controller: reviewTextController,
                        decoration: InputDecoration(
                          hintText: "Add description about the product.",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      // Guidelines
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 18, color: Colors.grey.shade600),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "You can write about the fit, material quality, colour, comfort etc. Refrain from mentioning delivery or packaging related feedback.",
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 20),
                      Text(
                        "By submitting this review, you give us consent to publish and process personal information in accordance with Terms Of Use and Privacy Policy",
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 20),
                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ThankYouPage(),
                              ),
                            );
                            // final request = ReviewRequestModel(
                            //   rating: ratingValue,
                            //   comment: reviewTextController.text.trim(),
                            //   purchasedVeriation: "Large White",
                            //   images: selectedImages.map((xfile) => xfile.path).toList(),
                            // );
                            //
                            // context.read<ReviewRatingBloc>().add(
                            //   ReviewRatingPostEvent(
                            //     reviewRequest: request,
                            //     productId: "10",
                            //   ),
                            // );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text("Submit →"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
