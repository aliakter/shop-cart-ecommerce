import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ThankYouPage extends StatefulWidget {
  const ThankYouPage({super.key});

  @override
  State<ThankYouPage> createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {

  final List<Product> products = [
    Product(
      name: "HIGHLANDER",
      description: "HIGHLANDER Men Cotton Straight Fit Light Fade Jeans",
      imagePath: "assets/images/men.jpg",
    ),
    Product(
      name: "Bata",
      description: "Bata Men Thong Flip-Flops",
      imagePath: "assets/images/men.jpg",
    ),
    Product(
      name: "Roadster",
      description: "The Roadster Life Co. Contrast Piping Drop-Sleeves Pure Cotton Relaxed Fit T...",
      imagePath: "assets/images/men.jpg",
    ),
    Product(
      name: "T-shirt",
      description: "The Roadster Life Co. Contrast Piping Drop-Sleeves Pure Cotton Relaxed Fit T...",
      imagePath: "assets/images/men.jpg",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      "assets/images/men.jpg", // <-- Replace with your asset
                      height: 150,
                      width: 130,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Thank you for sharing your review",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: Divider(),
            ),
            SizedBox(height: 14),
            // Rate other products section
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Rate other products",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
            SizedBox(height: 14),
            Divider(),
            // SizedBox(height: 10),
            ...products.map((product) => ProductRatingCard(product: product)),
          ],
        ),
      ),
    );
  }
}

class Product {
  final String name;
  final String description;
  final String imagePath;

  Product({
    required this.name,
    required this.description,
    required this.imagePath,
  });
}

class ProductRatingCard extends StatefulWidget {
  final Product product;

  const ProductRatingCard({super.key, required this.product});

  @override
  ProductRatingCardState createState() => ProductRatingCardState();
}

class ProductRatingCardState extends State<ProductRatingCard> {
  double _rating = 2.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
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
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  widget.product.imagePath,
                  height: 100,
                  width: 80,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      widget.product.description,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    RatingBar.builder(
                      initialRating: _rating,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: false,
                      itemCount: 5,
                      itemSize: 20,
                      ignoreGestures: true,
                      itemPadding: EdgeInsets.symmetric(horizontal: 1.5),
                      itemBuilder:
                          (context, _) => Icon(Icons.star, color: Colors.amber),
                      onRatingUpdate: (rating) {
                        setState(() {
                          _rating = rating;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2),
      ],
    );
  }
}
