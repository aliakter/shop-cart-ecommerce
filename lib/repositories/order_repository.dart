import 'package:shop_cart/models/cart_item.dart';
import 'package:shop_cart/models/order.dart';
import 'package:shop_cart/models/user.dart';

/*class OrderRepository {
  List<Order> _orders = [];

  List<Order> getOrders() {
    if (_orders.isEmpty) {
      _initMockOrders();
    }
    return _orders;
  }

  Order? getOrder(String id) {
    return _orders.firstWhere((order) => order.id == id, orElse: () => Order(
      id: '',
      date: DateTime.now(),
      items: [],
      status: OrderStatus.pendingAccept,
      deliveryAddress: AuthRepository.getDefaultUser(),
      billingAddress: AuthRepository.getDefaultUser(),
      totalBeforeTax: 0,
      offerDiscount: 0,
      shippingFee: 0,
      grandTotal: 0,
      savings: 0,
      paymentMethod: '',
      tracking: [],
    ));
  }

  List<TrackingStep> getTracking(String id) {
    final order = getOrder(id);
    return order?.tracking ?? [];
  }

  Future<Order> createOrder(List<CartItem> items, User address, String paymentMethod) async {
    final now = DateTime.now();
    final orderId = 'MID-${now.millisecondsSinceEpoch}';

    double totalBeforeTax = items.fold(0, (sum, item) => sum + (item.price * item.quantity));
    double offerDiscount = 5;
    double shippingFee = 0;
    double grandTotal = totalBeforeTax - offerDiscount + shippingFee;
    double savings = offerDiscount;

    final orderItems = items.map((item) => OrderItem.fromCartItem(item, OrderStatus.pendingAccept)).toList();

    final newOrder = Order(
      id: orderId,
      date: now,
      items: orderItems,
      status: OrderStatus.pendingAccept,
      deliveryAddress: address,
      billingAddress: address,
      totalBeforeTax: totalBeforeTax,
      offerDiscount: offerDiscount,
      shippingFee: shippingFee,
      grandTotal: grandTotal,
      savings: savings,
      paymentMethod: paymentMethod,
      tracking: [TrackingStep(status: 'Submitted', date: now)],
    );

    _orders.add(newOrder);
    return newOrder;
  }

  void updateOrderStatus(String id, OrderStatus newStatus) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index != -1) {
      final updatedOrder = Order(
        id: _orders[index].id,
        date: _orders[index].date,
        items: _orders[index].items,
        status: newStatus,
        deliveryAddress: _orders[index].deliveryAddress,
        billingAddress: _orders[index].billingAddress,
        totalBeforeTax: _orders[index].totalBeforeTax,
        offerDiscount: _orders[index].offerDiscount,
        shippingFee: _orders[index].shippingFee,
        grandTotal: _orders[index].grandTotal,
        savings: _orders[index].savings,
        paymentMethod: _orders[index].paymentMethod,
        tracking: [..._orders[index].tracking, TrackingStep(status: newStatus.toString().split('.').last.capitalize(), date: DateTime.now())],
      );
      _orders[index] = updatedOrder;
    }
  }

  void _initMockOrders() {
    _orders.add(Order(
      id: 'MID-00000003985',
      date: DateTime(2025, 8, 12, 13, 0),
      items: [
        OrderItem(
          name: 'Hjdidjjh',
          imageUrl: 'assets/images/saree.jpg',
          price: 56,
          quantity: 2,
          color: '',
          size: '56 ',
          seller: 'Lara Nikoska',
          status: OrderStatus.pendingAccept,
        ),
        OrderItem(
          name: 'Printed Sweatshirt',
          imageUrl: 'assets/images/saree.jpg',
          price: 40,
          quantity: 1,
          color: 'Grey',
          size: '40',
          seller: 'Jakub J',
          status: OrderStatus.pendingAccept,
        ),
      ],
      status: OrderStatus.pendingAccept,
      deliveryAddress: User(
        id: '1',
        role: UserRole.customer,
        firstName: 'Mitesh',
        lastName: 'G',
        address: 'Shop no 301, Bandra, Mumbai, Maharashtra, 411014, India',
        phone: '+91-888-847-7619',
      ),
      billingAddress: User(
        id: '1',
        role: UserRole.customer,
        firstName: 'Mitesh',
        lastName: 'G',
        address: 'Shop no 301, Bandra, Mumbai, Maharashtra, 411014, India',
        phone: '+91-888-847-7619',
      ),
      totalBeforeTax: 177,
      offerDiscount: 5,
      shippingFee: 0,
      grandTotal: 172,
      savings: 5,
      paymentMethod: 'Cash On Delivery',
      tracking: [
        TrackingStep(status: 'Submitted', date: DateTime(2025, 7, 14, 1, 6)),
        TrackingStep(status: 'Accepted', date: DateTime(2025, 7, 14, 1, 6)),
        TrackingStep(status: 'Cancelled', date: DateTime(2025, 7, 21, 1, 34)),
      ],
    ));

    _orders.add(Order(
      id: 'MID-00000003889',
      date: DateTime(2025, 7, 14, 1, 6),
      items: [
        OrderItem(
          name: 'Samsung A13 6+128GB',
          imageUrl: 'assets/images/iphone.png',
          price: 98.99,
          quantity: 1,
          color: 'Grey',
          size: '',
          seller: 'Pantera Sonia Lipkowska',
          status: OrderStatus.pendingAccept,
        ),
        OrderItem(
          name: 'Apple iPhone 14 (128 GB)',
          imageUrl: 'assets/images/iphone.png',
          price: 0,
          quantity: 1,
          color: 'Red',
          size: '',
          seller: 'Sharp Style Spot',
          status: OrderStatus.cancelled,
        ),
      ],
      status: OrderStatus.pendingAccept,
      deliveryAddress: AuthRepository.getDefaultUser(),
      billingAddress: AuthRepository.getDefaultUser(),
      totalBeforeTax: 98.99,
      offerDiscount: 0,
      shippingFee: 0,
      grandTotal: 98.99,
      savings: 0,
      paymentMethod: 'Cash On Delivery',
      tracking: [],
    ));
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }

  Future<Order> createOrder(List<CartItem> items, User address, String paymentMethod) async {
  final order = Order(
    id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
    date: DateTime.now(),
    items: items.map((item) => OrderItem.fromCartItem(item, OrderStatus.pendingAccept)).toList(),
    status: OrderStatus.pendingAccept,
    deliveryAddress: address,
    billingAddress: address,
    totalBeforeTax: items.fold(0, (sum, item) => sum + (item.oldPrice ?? item.price) * item.quantity),
    offerDiscount: 0,
    shippingFee: 0,
    grandTotal: items.fold(0, (sum, item) => sum + item.price * item.quantity),
    savings: items.fold(0, (sum, item) => sum + ((item.oldPrice ?? item.price) - item.price) * item.quantity),
    paymentMethod: paymentMethod,
    tracking: [
      TrackingStep(
        status: 'Order Placed',
        date: DateTime.now(),
      ),
    ],
  );
  
  _orders.add(order);
  return order;
}
}*/
class OrderRepository {
  final List<Order> _orders = [];
  
  // Initialize with mock data if needed
  OrderRepository() {
    _initMockOrders();
  }

  List<Order> getOrders() => _orders;

  Order? getOrder(String id) => _orders.firstWhere(
    (order) => order.id == id,
    orElse: () => throw Exception('Order not found'),
  );

  Future<Order> createOrder(List<CartItem> items, User address, String paymentMethod) async {
    final now = DateTime.now();
    final orderId = 'ORD-${now.millisecondsSinceEpoch}';

    final order = Order(
      id: orderId,
      date: now,
      items: items.map((item) => OrderItem.fromCartItem(item, OrderStatus.pendingAccept)).toList(),
      status: OrderStatus.pendingAccept,
      deliveryAddress: address,
      billingAddress: address,
      totalBeforeTax: items.fold(0, (sum, item) => sum + (item.oldPrice ?? item.price) * item.quantity),
      offerDiscount: 5, // Fixed discount or calculate dynamically
      shippingFee: 0,
      grandTotal: items.fold(0.0, (sum, item) => sum + item.price * item.quantity) - 5,
      savings: 5,
      paymentMethod: paymentMethod,
      tracking: [TrackingStep(status: 'Order Placed', date: now)],
    );

    _orders.add(order);
    return order;
  }

  void updateOrderStatus(String id, OrderStatus newStatus) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index != -1) {
      final updatedOrder = _orders[index].copyWith(
        status: newStatus,
        tracking: [
          ..._orders[index].tracking,
          TrackingStep(
            status: newStatus.toString().split('.').last,
            date: DateTime.now(),
          ),
        ],
      );
      _orders[index] = updatedOrder;
    }
  }

  void _initMockOrders() {
    // Your existing mock data initialization
  }
}

// Add this extension in a separate file (e.g., extensions/string_extensions.dart)
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}