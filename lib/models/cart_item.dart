// cart_item.dart
class CartItem {
  final String name;
  final String imageUrl;
  final double price;
  final double? oldPrice;
  final String? discount;
  final String seller;
  final String color;
  final String size;
  final int quantity;

  CartItem({
    required this.name,
    required this.imageUrl,
    required this.price,
    this.oldPrice,
    this.discount,
    required this.seller,
    required this.color,
    required this.size,
    this.quantity = 1,
  });

  CartItem copyWith({
    String? name,
    String? imageUrl,
    double? price,
    double? oldPrice,
    String? discount,
    String? seller,
    String? color,
    String? size,
    int? quantity,
  }) {
    return CartItem(
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      discount: discount ?? this.discount,
      seller: seller ?? this.seller,
      color: color ?? this.color,
      size: size ?? this.size,
      quantity: quantity ?? this.quantity,
    );
  }
}

