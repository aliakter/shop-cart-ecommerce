import 'package:flutter/material.dart';

class ImageUtils {
  static const String baseAssetPath = 'assets/';
  
  static Widget getCategoryImage(String imageName, {double radius = 30.0}) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: AssetImage(imageName),
    );
  }

  static Widget getStreamImage(String imageName, {double width = 150.0, double height = 200.0}) {
    return Image.asset(
      '$baseAssetPath$imageName',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  static Widget getDealImage(String imageName, {double width = 150.0, double height = 150.0}) {
    return Image.asset(
      '$baseAssetPath$imageName',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  static Widget getPlaceholderImage({double width = 150.0, double height = 200.0}) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: Center(child: Text('Image not available')),
    );
  }
}