
import 'package:shop_cart/models/user.dart';

class Review {
  final String id;
  final String userId;
  final String vendorId;
  final String? productId;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final User? user; // Expanded user info

  Review({
    required this.id,
    required this.userId,
    required this.vendorId,
    this.productId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.user,
  });

  Review copyWith({
    String? id,
    String? userId,
    String? vendorId,
    String? productId,
    double? rating,
    String? comment,
    DateTime? createdAt,
    User? user,
  }) {
    return Review(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vendorId: vendorId ?? this.vendorId,
      productId: productId ?? this.productId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
    );
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      userId: json['userId'] as String,
      vendorId: json['vendorId'] as String,
      productId: json['productId'] as String?,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vendorId': vendorId,
      'productId': productId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'user': user?.toJson(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          vendorId == other.vendorId &&
          productId == other.productId &&
          rating == other.rating &&
          comment == other.comment &&
          createdAt == other.createdAt &&
          user == other.user;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      vendorId.hashCode ^
      (productId?.hashCode ?? 0) ^
      rating.hashCode ^
      comment.hashCode ^
      createdAt.hashCode ^
      (user?.hashCode ?? 0);
}