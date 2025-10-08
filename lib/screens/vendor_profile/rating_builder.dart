import 'package:flutter/material.dart';

class RatingBuilder extends StatelessWidget {
  final double rating;
  final double size;
  final Color filledColor;
  final Color unfilledColor;

  const RatingBuilder({
    super.key,
    required this.rating,
    this.size = 20,
    this.filledColor = Colors.black,
    this.unfilledColor = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          // filled star
          return Icon(Icons.star, color: filledColor, size: size);
        } else if (index < rating) {
          // half star
          return Icon(Icons.star_half, color: filledColor, size: size);
        } else {
          // empty star
          return Icon(Icons.star_border, color: unfilledColor, size: size);
        }
      }),
    );
  }
}
