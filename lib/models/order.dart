// models/order.dart
import 'package:shop_cart/models/cart_item.dart';
import 'package:shop_cart/models/user.dart';

enum OrderStatus {
  pendingAccept,
  submitted,
  accepted,
  shipped,
  delivered,
  cancelled,
  returnInitiated,
  returnCompleted,
  returnCancelled,
}

class Order {
  final String id;
  final DateTime date;
  final List<OrderItem> items;
  final OrderStatus status;
  final User deliveryAddress;
  final User billingAddress;
  final double totalBeforeTax;
  final double offerDiscount;
  final double shippingFee;
  final double grandTotal;
  final double savings;
  final String paymentMethod;
  final List<TrackingStep> tracking;

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.status,
    required this.deliveryAddress,
    required this.billingAddress,
    required this.totalBeforeTax,
    required this.offerDiscount,
    required this.shippingFee,
    required this.grandTotal,
    required this.savings,
    required this.paymentMethod,
    required this.tracking,
  });
   Order copyWith({
    OrderStatus? status,
    List<TrackingStep>? tracking,
  }) {
    return Order(
      id: id,
      date: date,
      items: items,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress,
      billingAddress: billingAddress,
      totalBeforeTax: totalBeforeTax,
      offerDiscount: offerDiscount,
      shippingFee: shippingFee,
      grandTotal: grandTotal,
      savings: savings,
      paymentMethod: paymentMethod,
      tracking: tracking ?? this.tracking,
    );
  }
}

class OrderItem extends CartItem {
  final OrderStatus status;

  OrderItem({
    required super.name,
    required super.imageUrl,
    required super.price,
    super.oldPrice,
    super.discount,
    required super.seller,
    required super.color,
    required super.size,
    required super.quantity,
    required this.status,
  });

  factory OrderItem.fromCartItem(CartItem item, OrderStatus status) {
    return OrderItem(
      name: item.name,
      imageUrl: item.imageUrl,
      price: item.price,
      oldPrice: item.oldPrice,
      discount: item.discount,
      seller: item.seller,
      color: item.color,
      size: item.size,
      quantity: item.quantity,
      status: status,
    );
  }
}

class TrackingStep {
  final String status;
  final DateTime date;

  TrackingStep({required this.status, required this.date});
}