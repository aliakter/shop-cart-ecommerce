// import 'package:flutter/material.dart';
// import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
// import 'package:shop_cart/screens/bank_account/add_new_bank_account_screen.dart';
//
// class ReturnRequestScreen extends StatefulWidget {
//   const ReturnRequestScreen({super.key});
//
//   @override
//   State<ReturnRequestScreen> createState() => _ReturnRequestScreenState();
// }
//
// class _ReturnRequestScreenState extends State<ReturnRequestScreen> {
//   final reasonReturnController = TextEditingController();
//   String? _selectedBankAccount;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: BackButton(color: Colors.black),
//         elevation: 0,
//         title: Text(
//           "Request Return",
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//         ),
//         // toolbarHeight: 40,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               padding: EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'The bear house solid men polo neck purple T-shirt',
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           style: TextStyle(
//                             fontWeight: FontWeight.w500,
//                             fontSize: 18,
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Text(
//                           'XL, Purple | Quantity: 2',
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                             fontSize: 13,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         SizedBox(height: 4),
//                         SizedBox(height: 4),
//                         Text(
//                           '₹430',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 22,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.asset(
//                       "assets/images/men.jpg",
//                       height: 100,
//                       width: 80,
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 16, right: 16, top: 10),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "What do you want in return",
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                   ),
//                   SizedBox(height: 10),
//                   RadioListTile<String>(
//                     title: Text(
//                       "Refund",
//                       style: TextStyle(
//                         color: Colors.black,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     contentPadding: EdgeInsets.zero,
//                     fillColor: MaterialStateProperty.resolveWith<Color?>((
//                       states,
//                     ) {
//                       if (states.contains(MaterialState.selected)) {
//                         return Colors.lightBlue;
//                       }
//                       return Colors.grey;
//                     }),
//                     activeColor: Colors.lightBlue,
//                     value: "refund",
//                     groupValue: "refund",
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 12, right: 16, bottom: 10, top: 12),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Radio<String>(
//                     value: "bank_account",
//                     groupValue: "bank_account",
//                     // always selected
//                     activeColor: Colors.lightBlue,
//                     fillColor: MaterialStateProperty.resolveWith<Color?>((
//                       states,
//                     ) {
//                       if (states.contains(MaterialState.selected)) {
//                         return Colors.lightBlue;
//                       }
//                       return Colors.grey;
//                     }),
//                     onChanged: null,
//                   ),
//                   SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Bank Account",
//                           style: TextStyle(
//                             color: Colors.black,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 16,
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Row(
//                           children: [
//                             Icon(
//                               Icons.timer_outlined,
//                               color: Colors.grey,
//                               size: 16,
//                             ),
//                             SizedBox(width: 6),
//                             Expanded(
//                               child: Text(
//                                 "Refund within 5-7 days of pick-up",
//                                 style: TextStyle(
//                                   color: Colors.grey[600],
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 8),
//                         CustomDropdown(
//                           items: ['Free Shipping', 'Flat Rate'],
//                           hint: "Existing account",
//                           value: _selectedBankAccount,
//                           onChanged: (val) => setState(() => _selectedBankAccount = val),
//                         ),
//                         SizedBox(height: 16),
//                         GestureDetector(
//                           onTap: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => const AddNewBankAccountScreen(),
//                               ),
//                             );
//                           },
//                           child: Text(
//                             "+ Add New Account",
//                             style: TextStyle(
//                               color: Colors.blueAccent,
//                               fontWeight: FontWeight.w400,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 14),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 16, right: 16, bottom: 10, top: 12),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "PICK UP AND DELIVERY",
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
//                     ),
//                     Divider(),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text("Mitesh G", style: TextStyle(fontSize: 14)),
//                             Text("123 Main St, Mumbai, Maharashtra 400001", style: TextStyle(fontSize: 14)),
//                             Text("India", style: TextStyle(fontSize: 14)),
//                           ],
//                         ),
//                         SizedBox(
//                           width: 80,
//                           height: 38,
//                           child: OutlinedButton(
//                             onPressed: () {},
//                             style: OutlinedButton.styleFrom(
//                               side: BorderSide(color: Colors.black, width: 1), // Border
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(6), // corner radius
//                               ),
//                               padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//                             ),
//                             child: Text(
//                               "Change",
//                               style: TextStyle(color: Colors.black), // Text color
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Reason Return",
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                   ),
//                   SizedBox(height: 10),
//                   TextFormField(
//                     maxLines: 4,
//                     controller: reasonReturnController,
//                     decoration: InputDecoration(
//                       hintText: "Comments",
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "We hope you understand that we can only accept items for return, if they have not been used or damaged.\n\n"
//                         "The brand's original packaging (if present), MRP tags/labels and accessories also need to be returned along with the item. Please ensure any personal data (in Electronics products) is erased.",
//                     style: TextStyle(fontSize: 13, color: Colors.black87),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 4),
//             Container(
//               padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.3), // Shadow color
//                     spreadRadius: 2, // Spread of the shadow
//                     blurRadius: 5, // Blur effect
//                     offset: Offset(0, 3), // Shadow position (x, y)
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     // Navigator.push(
//                     //   context,
//                     //   MaterialPageRoute(
//                     //     builder: (_) => const ThankYouPage(),
//                     //   ),
//                     // );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.black,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(vertical: 14),
//                   ),
//                   child: Text("Continue"),
//                 ),
//               ),
//             ),
//             SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
import 'package:shop_cart/screens/bank_account/add_new_bank_account_screen.dart';
import 'package:video_player/video_player.dart';

class ReturnRequestScreen extends StatefulWidget {
  const ReturnRequestScreen({super.key});

  @override
  State<ReturnRequestScreen> createState() => _ReturnRequestScreenState();
}

class _ReturnRequestScreenState extends State<ReturnRequestScreen> {
  final reasonReturnController = TextEditingController();
  bool isStepTwo = false;
  String? _selectedBankAccount;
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
          "Request Return",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            productInfoSection(),
            if (!isStepTwo) ...[
              SizedBox(height: 4),
              commentSection(),
            ] else ...[
              refundBankPickupSection(),
            ],
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3), // Shadow color
                    spreadRadius: 2, // Spread of the shadow
                    blurRadius: 5, // Blur effect
                    offset: Offset(0, 3), // Shadow position (x, y)
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "We hope you understand that we can only accept items for return, if they have not been used or damaged.\n\n"
                        "The brand's original packaging (if present), MRP tags/labels and accessories also need to be returned along with the item. Please ensure any personal data (in Electronics products) is erased.",
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 30, right: 30),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'By tapping on "Submit Request" I agree to ',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                  children: [
                    TextSpan(
                      text: "Terms and Conditions",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue, // highlight color
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: " of refunds.",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            continueButton(),
          ],
        ),
      ),
    );
  }

  Widget productInfoSection() {
    return Container(
      padding: EdgeInsets.only(left: 12, right: 16, bottom: 10, top: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3), // Shadow color
            spreadRadius: 2, // Spread of the shadow
            blurRadius: 5, // Blur effect
            offset: Offset(0, 3), // Shadow position (x, y)
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The bear house solid men polo neck purple T-shirt',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                ),
                SizedBox(height: 4),
                Text(
                  'XL, Purple | Quantity: 2',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  '₹430',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              "assets/images/men.jpg",
              height: 100,
              width: 80,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  Widget commentSection() {
    return Container(
      padding: EdgeInsets.only(left: 12, right: 16, bottom: 10, top: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3), // Shadow color
            spreadRadius: 2, // Spread of the shadow
            blurRadius: 5, // Blur effect
            offset: Offset(0, 3), // Shadow position (x, y)
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Reason Return",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height: 12),
          // Photos & Video Section
          Center(child: Text("Photos & Video", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16))),
          SizedBox(height: 6),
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
                    label: Text("Add photos", textAlign: TextAlign.center),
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
                  label: Text("Add a video", textAlign: TextAlign.center),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    side: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SizedBox(height: 10),
          TextFormField(
            maxLines: 4,
            controller: reasonReturnController,
            decoration: InputDecoration(
              hintText: "Comments",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget continueButton() {
    return Container(
      padding: EdgeInsets.all(16),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            isStepTwo = true;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(isStepTwo == true ? "Submit" : "Continue"),
      ),
    );
  }

  Widget refundBankPickupSection() {
    return Column(
      children: [
        SizedBox(height: 4),
        // Refund Section
        Container(
          padding: EdgeInsets.only(left: 16, right: 16, top: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3), // Shadow color
                spreadRadius: 2, // Spread of the shadow
                blurRadius: 5, // Blur effect
                offset: Offset(0, 3), // Shadow position (x, y)
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What do you want in return",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 10),
              RadioListTile<String>(
                title: Text(
                  "Refund",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                fillColor: MaterialStateProperty.resolveWith<Color?>((
                    states,
                    ) {
                  if (states.contains(MaterialState.selected)) {
                    return Colors.lightBlue;
                  }
                  return Colors.grey;
                }),
                activeColor: Colors.lightBlue,
                value: "refund",
                groupValue: "refund",
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        // Bank Account Section
        Container(
          padding: EdgeInsets.only(left: 12, right: 16, bottom: 10, top: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3), // Shadow color
                spreadRadius: 2, // Spread of the shadow
                blurRadius: 5, // Blur effect
                offset: Offset(0, 3), // Shadow position (x, y)
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Radio<String>(
                value: "bank_account",
                groupValue: "bank_account",
                // always selected
                activeColor: Colors.lightBlue,
                fillColor: MaterialStateProperty.resolveWith<Color?>((states,) {
                  if (states.contains(MaterialState.selected)) {
                    return Colors.lightBlue;
                  }
                  return Colors.grey;
                }),
                onChanged: null,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Bank Account",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: Colors.grey,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Refund within 5-7 days of pick-up",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    CustomDropdown(
                      items: ['Pubali Bank 045', 'Sonali Bank 332'],
                      hint: "Existing account",
                      value: _selectedBankAccount,
                      onChanged: (val) =>
                          setState(() => _selectedBankAccount = val),
                    ),
                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddNewBankAccountScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "+ Add New Account",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SizedBox(height: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4),
        // Pick Up & Delivery Section
        Container(
          padding: EdgeInsets.only(left: 12, right: 16, bottom: 10, top: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3), // Shadow color
                spreadRadius: 2, // Spread of the shadow
                blurRadius: 5, // Blur effect
                offset: Offset(0, 3), // Shadow position (x, y)
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("PICK UP AND DELIVERY", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Divider(),
              Text("Mitesh G\n123 Main St, Mumbai, Maharashtra 400001\nIndia"),
            ],
          ),
        ),
      ],
    );
  }
}
