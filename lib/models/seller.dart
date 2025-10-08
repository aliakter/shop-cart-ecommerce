import 'package:equatable/equatable.dart';

class Seller extends Equatable {
  final String id;
  final String name;
  final String username;
  final String imageUrl;
  final String storeCoverImage; // New field
  final String? storeName; // Optional store name
  final double? sellerRating;
  final String? location;
  final bool isFollowing;

  const Seller({
    required this.id,
    required this.name,
    required this.username,
    required this.imageUrl,
    required this.storeCoverImage,
  this.storeName,
  this.sellerRating,
  this.location,
    this.isFollowing = false,
  });

  Seller copyWith({
    String? id,
    String? name,
    String? username,
    String? imageUrl,
    String? storeCoverImage,
  final String? storeName,
  final double? sellerRating,
   final String? location,
    bool? isFollowing,
  }) {
    return Seller(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      imageUrl: imageUrl ?? this.imageUrl,
      storeCoverImage: storeCoverImage ?? this.storeCoverImage,
    storeName: storeName ?? this.storeName,
    sellerRating: sellerRating??this.sellerRating,
    location: location??this.location,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  @override
  List<Object?> get props => [id, name, username, imageUrl, storeCoverImage, storeName, sellerRating, location, isFollowing];
}