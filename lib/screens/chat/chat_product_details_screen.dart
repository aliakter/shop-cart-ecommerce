import 'package:flutter/material.dart';
import 'package:shop_cart/components/custom_close_button.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class ChatProductDetailsScreen extends StatefulWidget {
  final int index;
  const ChatProductDetailsScreen({super.key, required this.index});

  @override
  State<ChatProductDetailsScreen> createState() => _ChatProductDetailsScreenState();
}

class _ChatProductDetailsScreenState extends State<ChatProductDetailsScreen> {
  final PageController pageController = PageController(initialPage: 0);
  Map<int, Color?> selectedColors = {};
  Map<int, String?> selectedSizes = {};
  final List<Color> demoColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
  ];
  final Map<Color, List<String>> sizeOptions = {
    Colors.red: ['S', 'M', 'L'],
    Colors.green: ['M', 'L', 'XL'],
    Colors.blue: ['S', 'L'],
  };

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setInnerState) {
        Color? selectedColor = selectedColors[widget.index];
        String? selectedSize = selectedSizes[widget.index];
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.90,
          builder: (context, scrollController) {
            return Stack(
              children: [
                SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 70),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            SizedBox(
                              height: 350,
                              child: PageView.builder(
                                controller: pageController,
                                itemCount: 1,
                                itemBuilder: (context, index) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.only(topLeft: Radius.circular(17), topRight: Radius.circular(17)),
                                    child: Image.asset(
                                      "assets/images/men.jpg",
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              top: 3,
                              right: 6,
                              child: CustomCloseButton(),
                            ),
                          ],
                        ),
                        Material(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Container(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Fabrilife Mens Premium T-shirt",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  PricePattern(
                                    priceText: 520.toString(),
                                    oldPriceText: "1920",
                                    discountText: 30.toString(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // if (selectedColor != null) ...[
                        SizedBox(height: 10),
                        Material(
                          elevation: 0.5,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14, right: 14),
                            child: Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children:
                                      demoColors.map((color) {
                                        bool isSelected = selectedColor == color;
                                        return GestureDetector(
                                          onTap: () {
                                            setInnerState(() {
                                              selectedColors[widget.index] = color;
                                              selectedSizes[widget.index] = null;
                                            });
                                          },
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isSelected ? Colors.blue : Colors.grey.shade300,
                                                width: isSelected ? 2 : 0,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // ],
                        if (selectedColor != null) ...[
                          SizedBox(height: 10),
                          //Sizes
                          Material(
                            elevation: 0.5,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14, right: 14),
                              child: Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      Text('Select Size', style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children:
                                        sizeOptions[selectedColor]!.map((size) {
                                          bool isSelected = selectedSize == size;
                                          return GestureDetector(
                                            onTap: () {
                                              setInnerState(() {
                                                selectedSizes[widget.index] = size;
                                              });
                                            },
                                            child: Container(
                                              width: 26,
                                              height: 26,
                                              padding: EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                                                  width: isSelected ? 2 : 0,
                                                ),
                                              ),
                                              child: Center(child: Text(size),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        // Description
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            elevation: 0.5,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text("To place an order, simply join a live shopping event or browse our catalog, click the Buy Now button on any product you like, add it to your cart, and complete the checkout process. You’ll be prompted to enter your shipping details and choose a payment method before confirming your purchase."),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Shipping Information
                        Material(
                          elevation: 0.5,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Shipping Information',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text("Online"),
                                  const SizedBox(height: 16),
                                  // Seller Info
                                  GestureDetector(
                                    onTap: () {
                                      // Navigator.push(
                                      //   context,
                                      //   MaterialPageRoute(
                                      //     builder: (_) => VendorProfileScreen(
                                      //       storeId: singleCategoryData.vendor.store.first.id,
                                      //       profileType: ProfileType.vendor,
                                      //       isCurrentUser: true,
                                      //     ),
                                      //   ),
                                      // );
                                    },
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Seller Info',
                                          style: TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Karim Rahman",
                                          style: const TextStyle(color: Colors.green),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '4.0 out of 5 | 50 Ratings',
                                          style: const TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Product Ratings & Reviews
                        GestureDetector(
                          onTap: () {
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //     builder: (_) => RatingsReviewsScreen(
                            //       productId: singleCategoryData.id,
                            //     ),
                            //   ),
                            // );
                          },
                          child: Material(
                            elevation: 0.5,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Product Ratings & Reviews',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        20.toString(),
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Flexible(
                                        fit: FlexFit.loose,
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            _buildRatingBar(5, 5, 12),
                                            _buildRatingBar(4, 4, 15),
                                            _buildRatingBar(3, 3, 13),
                                            _buildRatingBar(2, 2, 52),
                                            _buildRatingBar(1, 1, 14),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '4.2 Ratings and 23 Reviews',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                // Fixed "Add to Cart" button
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {},
                        child: const Text(
                          "Add to Bag",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRatingBar(int stars, int count, int totalReviews) {
    double progress = totalReviews > 0 ? count / totalReviews : 0.0;
    return Row(
      children: [
        Text('$stars ★'),
        const SizedBox(width: 8),
        Flexible(
          fit: FlexFit.loose,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: _getStarColor(stars),
          ),
        ),
        const SizedBox(width: 8),
        Text('$count'),
      ],
    );
  }

  Color _getStarColor(int stars) {
    switch (stars) {
      case 5:
        return Colors.green;
      case 4:
        return Colors.blue;
      case 3:
        return Colors.yellow;
      case 2:
        return Colors.orange;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
