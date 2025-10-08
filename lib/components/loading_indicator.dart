import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final Color? color;
  final double? height;
  final double? width;
  final double? strokeWidth;
  const LoadingIndicator({super.key, this.color, this.height, this.width, this.strokeWidth});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Center(
        child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
      ),
    );
  }
}
