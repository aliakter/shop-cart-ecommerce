// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shop_cart/blocs/auth/auth_bloc.dart';
// import 'package:shop_cart/blocs/auth/auth_state.dart';
// import 'package:shop_cart/blocs/chat_details_bloc.dart';
// import 'package:shop_cart/blocs/order/order_bloc.dart';
// import 'package:shop_cart/blocs/order/order_event.dart';
// import 'package:shop_cart/blocs/order/order_state.dart';
// import 'package:shop_cart/models/cart_item.dart';
// import 'package:shop_cart/models/chat.dart';
// import 'package:shop_cart/models/user.dart';
// import 'package:shop_cart/screens/go_live/select_products_screen.dart';
// import 'package:shop_cart/screens/add_product/choose_address_selection_screen.dart';
// import 'package:shop_cart/widgets/price_pattern.dart';

// class CreateOrderFromChatScreen extends StatefulWidget {
//   final Chat chat;
//   const CreateOrderFromChatScreen({super.key, required this.chat});

//   @override
//   State<CreateOrderFromChatScreen> createState() => _CreateOrderFromChatScreenState();
// }

// class _CreateOrderFromChatScreenState extends State<CreateOrderFromChatScreen> {
//   // Customer info
//   final _firstNameCtrl = TextEditingController();
//   final _lastNameCtrl = TextEditingController();
//   final _mobileCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();

//   // Address
//   final _pinCtrl = TextEditingController();
//   final _cityCtrl = TextEditingController();
//   final _stateCtrl = TextEditingController();
//   final _addressCtrl = TextEditingController();

//   // Cart items
//   final List<CartItem> _items = [];

//   // Promo
//   final _promoCtrl = TextEditingController();
//   double _promoDiscount = 0.0;

//   // Payment
//   String _paymentMethod = 'COD'; // COD | PREPAID

//   bool _posting = false;
//   User? _selectedAddressUser; // from AddressSelectionScreen

//   @override
//   void initState() {
//     super.initState();
//     // Prefill from current authenticated user where available
//     final authState = context.read<AuthBloc>().state;
//     if (authState is AuthAuthenticated) {
//       final u = authState.user;
//       _firstNameCtrl.text = u.firstName ?? '';
//       _lastNameCtrl.text = u.lastName ?? '';
//       _mobileCtrl.text = u.phone ?? '';
//       _emailCtrl.text = u.email ?? '';
//       _pinCtrl.text = u.pinCode ?? '';
//       _cityCtrl.text = u.city ?? '';
//       _stateCtrl.text = u.state ?? '';
//       _addressCtrl.text = u.address ?? '';
//       _selectedAddressUser = u;
//     }
//   }

//   @override
//   void dispose() {
//     _firstNameCtrl.dispose();
//     _lastNameCtrl.dispose();
//     _mobileCtrl.dispose();
//     _emailCtrl.dispose();
//     _pinCtrl.dispose();
//     _cityCtrl.dispose();
//     _stateCtrl.dispose();
//     _addressCtrl.dispose();
//     _promoCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _chooseAddress() async {
//     final picked = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const AddressSelectionScreen(),
//       ),
//     );
//     if (picked is User) {
//       setState(() {
//         _selectedAddressUser = picked;
//         _firstNameCtrl.text = picked.firstName ?? _firstNameCtrl.text;
//         _lastNameCtrl.text = picked.lastName ?? _lastNameCtrl.text;
//         _mobileCtrl.text = picked.phone ?? _mobileCtrl.text;
//         _emailCtrl.text = picked.email ?? _emailCtrl.text;
//         _pinCtrl.text = picked.pinCode ?? _pinCtrl.text;
//         _cityCtrl.text = picked.city ?? _cityCtrl.text;
//         _stateCtrl.text = picked.state ?? _stateCtrl.text;
//         _addressCtrl.text = picked.address ?? _addressCtrl.text;
//       });
//     }
//   }

//   Future<void> _pickProducts() async {
//     // Reuse SelectProductsScreen, then map deals to CartItem
//     final selected = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const SelectProductsScreen(),
//       ),
//     );
//     if (selected is List) {
//       setState(() {
//         for (final d in selected) {
//           try {
//             // Avoid duplicates: if exists, just increase quantity
//             final idx = _items.indexWhere((it) => it.name == d.name);
//             if (idx >= 0) {
//               _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + 1);
//             } else {
//               _items.add(CartItem(
//                 name: d.name,
//                 imageUrl: d.imageUrl,
//                 price: double.tryParse(d.price?.toString() ?? '') ?? 0.0,
//                 oldPrice: double.tryParse(d.oldPrice?.toString() ?? '') ?? null,
//                 discount: d.discount,
//                 seller: d.seller ?? (widget.chat.vendor.storeName ?? 'Seller'),
//                 color: d.color ?? '',
//                 size: d.size ?? '',
//                 quantity: 1,
//               ));
//             }
//           } catch (_) {}
//         }
//       });
//     }
//   }

//   void _applyPromo() {
//     final code = _promoCtrl.text.trim().toUpperCase();
//     // Simple demo logic
//     setState(() {
//       if (code == 'SAVE10') {
//         _promoDiscount = 10.0;
//       } else if (code == 'SAVE50') {
//         _promoDiscount = 50.0;
//       } else {
//         _promoDiscount = 0.0;
//       }
//     });
//   }

//   double get _subtotal => _items.fold(0.0, (s, it) => s + it.price * it.quantity);
//   double get _shipping => _items.isEmpty ? 0.0 : 0.0; // demo
//   double get _grandTotal => (_subtotal - _promoDiscount + _shipping).clamp(0.0, double.infinity);

//   bool _validate() {
//     if (_items.isEmpty) {
//       _toast('Please add products');
//       return false;
//     }
//     if (_firstNameCtrl.text.trim().isEmpty) {
//       _toast('Enter first name');
//       return false;
//     }
//     if (_lastNameCtrl.text.trim().isEmpty) {
//       _toast('Enter last name');
//       return false;
//     }
//     if (_mobileCtrl.text.trim().isEmpty) {
//       _toast('Enter mobile');
//       return false;
//     }
//     if (_selectedAddressUser == null) {
//       _toast('Select delivery address');
//       return false;
//     }
//     return true;
//   }

//   void _placeOrder() {
//     if (!_validate()) return;
//     setState(() => _posting = true);
//     final auth = context.read<AuthBloc>().state;
//     final currentUser = auth is AuthAuthenticated ? auth.user : User(id: 'guest', role: UserRole.customer);

//     final sel = _selectedAddressUser!;
//     final addressUser = User(
//       id: currentUser.id,
//       role: UserRole.customer,
//       firstName: _firstNameCtrl.text.trim(),
//       lastName: _lastNameCtrl.text.trim(),
//       phone: _mobileCtrl.text.trim(),
//       email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
//       pinCode: sel.pinCode ?? _pinCtrl.text.trim(),
//       city: sel.city ?? _cityCtrl.text.trim(),
//       state: sel.state ?? _stateCtrl.text.trim(),
//       address: sel.address ?? _addressCtrl.text.trim(),
//     );

//     context.read<OrderBloc>().add(CreateOrder(
//           items: _items,
//           address: addressUser,
//           paymentMethod: _paymentMethod == 'COD' ? 'Cash On Delivery' : 'Prepaid',
//         ));
//   }

//   void _onOrderSuccess(String orderId) {
//     final auth = context.read<AuthBloc>().state;
//     final currentUser = auth is AuthAuthenticated ? auth.user : User(id: 'guest', role: UserRole.customer);
//     final chatBloc = context.read<ChatBloc>();

//     if (_paymentMethod == 'COD') {
//       chatBloc.add(SendMessage(widget.chat.id, currentUser.id,
//           'Order $orderId placed via Cash on Delivery. Amount: ₹${_grandTotal.toStringAsFixed(2)}'));
//       Navigator.pop(context); // back to chat
//       return;
//     }

//     // Prepaid: simulate payment gateway link and QR code message
//     final payLink = 'https://pay.example.com/$orderId?amt=${_grandTotal.toStringAsFixed(2)}';
//     chatBloc.add(SendMessage(widget.chat.id, currentUser.id,
//         'Payment pending for Order $orderId. Pay using this link: $payLink'));
//     // Optionally send a QR hint text
//     chatBloc.add(SendMessage(widget.chat.id, currentUser.id,
//         'Scan QR in your browser to pay: $payLink'));
//     Navigator.pop(context);
//   }

//   void _toast(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<OrderBloc, OrderState>(
//       listener: (context, state) {
//         if (state is OrderCreatedSuccess) {
//           setState(() => _posting = false);
//           _onOrderSuccess(state.order.id);
//         } else if (state is OrderError) {
//           setState(() => _posting = false);
//           _toast(state.message);
//         } else if (state is OrderLoading) {
//           // keep spinner
//         }
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Create Order', style: TextStyle(color: Colors.black)),
//           backgroundColor: Colors.white,
//           iconTheme: const IconThemeData(color: Colors.black),
//         ),
//         backgroundColor: Colors.white,
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text('Customer Info', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Expanded(child: _input(label: 'First Name', ctrl: _firstNameCtrl)),
//                   const SizedBox(width: 12),
//                   Expanded(child: _input(label: 'Last Name', ctrl: _lastNameCtrl)),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               _input(label: 'Mobile', ctrl: _mobileCtrl, keyboardType: TextInputType.phone),
//               const SizedBox(height: 8),
//               _input(label: 'Email (optional)', ctrl: _emailCtrl, keyboardType: TextInputType.emailAddress),
//               const SizedBox(height: 16),
//               const Text('Delivery Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               _buildAddressSelector(),

//               const SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                   TextButton.icon(
//                     onPressed: _pickProducts,
//                     icon: const Icon(Icons.add),
//                     label: const Text('Add Products'),
//                   ),
//                 ],
//               ),
//               if (_items.isEmpty)
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
//                   child: const Text('No products added'),
//                 )
//               else
//                 Column(
//                   children: _items.asMap().entries.map((e) {
//                     final idx = e.key;
//                     final it = e.value;
//                     return Container(
//                       margin: const EdgeInsets.symmetric(vertical: 6),
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.black12),
//                       ),
//                       child: Row(
//                         children: [
//                           _buildProductThumbnail(it),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(it.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
//                                 const SizedBox(height: 2),
//                                 PricePattern(
//                                   priceText: it.price.toString(),
//                                   oldPriceText: it.oldPrice?.toString(),
//                                   discountText: it.discount,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Row(children: [
//                             IconButton(
//                               onPressed: () {
//                                 setState(() {
//                                   if (it.quantity > 1) {
//                                     _items[idx] = it.copyWith(quantity: it.quantity - 1);
//                                   }
//                                 });
//                               },
//                               icon: const Icon(Icons.remove_circle_outline),
//                             ),
//                             Text('${it.quantity}', style: const TextStyle(fontWeight: FontWeight.w600)),
//                             IconButton(
//                               onPressed: () {
//                                 setState(() {
//                                   _items[idx] = it.copyWith(quantity: it.quantity + 1);
//                                 });
//                               },
//                               icon: const Icon(Icons.add_circle_outline),
//                             ),
//                             IconButton(
//                               onPressed: () {
//                                 setState(() => _items.removeAt(idx));
//                               },
//                               icon: const Icon(Icons.delete_outline),
//                             ),
//                           ]),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//                 ),

//               const SizedBox(height: 16),
//               Row(children: [
//                 Expanded(child: _input(label: 'Promo code', ctrl: _promoCtrl)),
//                 const SizedBox(width: 8),
//                 ElevatedButton(onPressed: _applyPromo, style: ElevatedButton.styleFrom(backgroundColor: Colors.black), child: const Text('Apply', style: TextStyle(color: Colors.white))),
//               ]),

//               const SizedBox(height: 16),
//               const Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//               Wrap(
//                 spacing: 12,
//                 runSpacing: 4,
//                 crossAxisAlignment: WrapCrossAlignment.center,
//                 children: [
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Radio<String>(
//                         value: 'COD',
//                         groupValue: _paymentMethod,
//                         onChanged: (v) => setState(() => _paymentMethod = v ?? 'COD'),
//                       ),
//                       const Text('Cash on Delivery'),
//                     ],
//                   ),
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Radio<String>(
//                         value: 'PREPAID',
//                         groupValue: _paymentMethod,
//                         onChanged: (v) => setState(() => _paymentMethod = v ?? 'PREPAID'),
//                       ),
//                       const Text('Prepaid (QR/Link)'),
//                     ],
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 16),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _summaryRow('Subtotal', '₹${_subtotal.toStringAsFixed(2)}'),
//                     _summaryRow('Shipping', '₹${_shipping.toStringAsFixed(2)}'),
//                     _summaryRow('Promo discount', '-₹${_promoDiscount.toStringAsFixed(2)}'),
//                     const Divider(),
//                     _summaryRow('Total', '₹${_grandTotal.toStringAsFixed(2)}', bold: true),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 16),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _posting ? null : _placeOrder,
//                   style: ElevatedButton.styleFrom(backgroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
//                   child: _posting
//                       ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                       : const Text('Place Order', style: TextStyle(color: Colors.white)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // Build a product image thumbnail from CartItem.imageUrl
//   Widget _buildProductThumbnail(CartItem it) {
//     final url = it.imageUrl.trim();
//     final radius = BorderRadius.circular(8);
//     Widget child;
//     if (url.isEmpty) {
//       child = _thumbPlaceholder();
//     } else if (url.startsWith('http://') || url.startsWith('https://')) {
//       child = ClipRRect(
//         borderRadius: radius,
//         child: Image.network(
//           url,
//           width: 56,
//           height: 56,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => _thumbPlaceholder(),
//         ),
//       );
//     } else {
//       // Treat as asset path by default
//       child = ClipRRect(
//         borderRadius: radius,
//         child: Image.asset(
//           url,
//           width: 56,
//           height: 56,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => _thumbPlaceholder(),
//         ),
//       );
//     }
//     return SizedBox(width: 56, height: 56, child: child);
//   }

//   Widget _thumbPlaceholder() {
//     return Container(
//       width: 56,
//       height: 56,
//       decoration: BoxDecoration(
//         color: Colors.grey[200],
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.black12),
//       ),
//       child: const Icon(Icons.image_not_supported, color: Colors.black26, size: 20),
//     );
//   }

//   // Address selector UI similar to Add Product screen
//   Widget _buildAddressSelector() {
//     final user = _selectedAddressUser;
//     final addressText = user == null
//         ? ''
//         : [
//             '${(user.firstName ?? '').trim()} ${(user.lastName ?? '').trim()}'.trim(),
//             if ((user.phone ?? '').isNotEmpty) user.phone!,
//             [
//               user.address ?? '',
//               user.city ?? '',
//               user.state ?? '',
//               user.pinCode ?? '',
//             ].where((e) => e.toString().trim().isNotEmpty).join(', '),
//           ].where((e) => e.toString().trim().isNotEmpty).join('\n');

//     final lines = addressText.split('\n').length;
//     final maxLines = lines.clamp(1, 3);

//     return InkWell(
//       onTap: _chooseAddress,
//       child: IgnorePointer(
//         child: TextField(
//           controller: TextEditingController(text: addressText),
//           maxLines: maxLines,
//           decoration: InputDecoration(
//             hintText: 'Select Address',
//             hintStyle: TextStyle(color: Colors.grey[500]),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.grey),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.grey),
//             ),
//             filled: true,
//             fillColor: Colors.grey[50],
//             suffixIcon: Icon(Icons.chevron_right, color: Colors.grey[600]),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           ),
//           readOnly: true,
//           style: const TextStyle(color: Colors.black),
//         ),
//       ),
//     );
//   }

//   Widget _input({required String label, required TextEditingController ctrl, TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
//         const SizedBox(height: 6),
//         TextField(
//           controller: ctrl,
//           keyboardType: keyboardType,
//           maxLines: maxLines,
//           decoration: InputDecoration(
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _summaryRow(String k, String v, {bool bold = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(k, style: TextStyle(color: Colors.black87, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
//           Text(v, style: TextStyle(color: Colors.black, fontWeight: bold ? FontWeight.w700 : FontWeight.w600)),
//         ],
//       ),
//     );
//   }

//   // PricePattern used above for consistent pricing UI
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/chat_bloc.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/order/order_event.dart';
import 'package:shop_cart/blocs/order/order_state.dart';
import 'package:shop_cart/models/cart_get_response.dart';
import 'package:shop_cart/models/cart_item.dart';
import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/models/order.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/repositories/order_repository.dart';
import 'package:shop_cart/screens/go_live/select_products_screen.dart';
import 'package:shop_cart/screens/address/choose_address_selection_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class CreateOrderFromChatScreen extends StatefulWidget {
  final Chat chat;
  const CreateOrderFromChatScreen({super.key, required this.chat});

  @override
  State<CreateOrderFromChatScreen> createState() => _CreateOrderFromChatScreenState();
}

class _CreateOrderFromChatScreenState extends State<CreateOrderFromChatScreen> {
  // Customer info
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Address
  final _pinCtrl = TextEditingController();
  
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // Cart items
  final List<CartItemData> _items = [];

  // Promo
  final _promoCtrl = TextEditingController();
  double _promoDiscount = 0.0;

  // Payment
  String _paymentMethod = 'COD'; // COD | PREPAID

  bool _posting = false;
  User? _selectedAddressUser; // from AddressSelectionScreen
  final _orderRepo = OrderRepository();

  @override
  void initState() {
    super.initState();
    // Prefill from current authenticated user where available
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final u = authState.user;
      _firstNameCtrl.text = u.firstName ?? '';
      _lastNameCtrl.text = u.lastName ?? '';
      _mobileCtrl.text = u.phone ?? '';
      _emailCtrl.text = u.email ?? '';
      _pinCtrl.text = u.pinCode ?? '';
      _cityCtrl.text = u.city ?? '';
      _stateCtrl.text = u.state ?? '';
      _addressCtrl.text = u.address ?? '';
      _selectedAddressUser = u;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _pinCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _addressCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _chooseAddress() async {
    final picked = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChooseAddressSelectionScreen(),
      ),
    );
    if (picked is User) {
      setState(() {
        _selectedAddressUser = picked;
        _firstNameCtrl.text = picked.firstName ?? _firstNameCtrl.text;
        _lastNameCtrl.text = picked.lastName ?? _lastNameCtrl.text;
        _mobileCtrl.text = picked.phone ?? _mobileCtrl.text;
        _emailCtrl.text = picked.email ?? _emailCtrl.text;
        _pinCtrl.text = picked.pinCode ?? _pinCtrl.text;
        _cityCtrl.text = picked.city ?? _cityCtrl.text;
        _stateCtrl.text = picked.state ?? _stateCtrl.text;
        _addressCtrl.text = picked.address ?? _addressCtrl.text;
      });
    }
  }

  Future<void> _pickProducts() async {
    // Reuse SelectProductsScreen, then map deals to CartItem
    final selected = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SelectProductsScreen(),
      ),
    );
    if (selected is List) {
      setState(() {
        for (final d in selected) {
          try {
            // // Avoid duplicates: if exists, just increase quantity
            // final idx = _items.indexWhere((it) => it.name == d.name);
            // if (idx >= 0) {
            //   _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + 1);
            // } else {
            //   _items.add(CartItemData(
            //     name: d.name,
            //     imageUrl: d.imageUrl,
            //     price: double.parse(d.price.replaceAll(' zł', '')),
            //     oldPrice: d.oldPrice.isNotEmpty ? double.parse(d.oldPrice.replaceAll(' zł', '')) : null,
            //     discount: d.discount,
            //     seller: d.seller ?? 'Unknown',
            //     color: '',
            //     size: '',
            //     quantity: 1,
            //   ));
            // }
          } catch (e) {}
        }
      });
    }
  }

  // double get _subtotal => _items.fold(0, (sum, it) => sum + it.price * it.quantity);
  //
  // double get _totalSavings => _items.fold(0, (sum, it) => sum + ((it.oldPrice ?? it.price) - it.price) * it.quantity);
  //
  // double get _grandTotal => _subtotal - _promoDiscount;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderCreatedSuccess) { // Changed from OrderCreated to OrderCreatedSuccess
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order created successfully!')));
        } else if (state is OrderError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create Order'),
          actions: [
            if (_items.isNotEmpty)
              TextButton(
                onPressed: _posting
                    ? null
                    : () async {
                        setState(() => _posting = true);
                        try {
                          final address = User(
                            id: '',
                            role: UserRole.customer,
                            deviceId: '',
                            username: '',
                            phone: _mobileCtrl.text.trim(),
                            email: _emailCtrl.text.trim(),
                            firstName: _firstNameCtrl.text.trim(),
                            lastName: _lastNameCtrl.text.trim(),
                            pinCode: _pinCtrl.text.trim(),
                            city: _cityCtrl.text.trim(),
                            state: _stateCtrl.text.trim(),
                            address: _addressCtrl.text.trim(),
                            createdAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                            status: 'active',
                          );

                          context.read<OrderBloc>().add(CreateOrder(
                            items: _items,
                            address: address,
                            paymentMethod: _paymentMethod,
                          ));

                          // Send order summary message to chat
                          final authState = context.read<AuthBloc>().state;
                          final currentUser = authState is AuthAuthenticated ? authState.user : AuthRepository.getDefaultUser();
                          // String content = '[Order] Creating order...\n' +
                          //     _items.map((it) =>
                          //         'Product: ${it.name}\nQuantity: ${it.quantity}\nPrice: ${it.price}\nImage: ${it.imageUrl}\n---'
                          //     ).join('\n');

                          // context.read<ChatBloc>().add(SendMessage(
                          //   widget.chat.id,
                          //   currentUser.id,
                          //   content,
                          // ));

                          // Wait for order creation to complete
                          await Future.delayed(Duration(seconds: 1));
                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                        } finally {
                          setState(() => _posting = false);
                        }
                      },
                child: _posting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Place Order', style: TextStyle(color: Colors.white)),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Info Section
              const Text('Customer Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _input(label: 'First Name', ctrl: _firstNameCtrl)),
                  const SizedBox(width: 12),
                  Expanded(child: _input(label: 'Last Name', ctrl: _lastNameCtrl)),
                ],
              ),
              const SizedBox(height: 12),
              _input(label: 'Mobile', ctrl: _mobileCtrl, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _input(label: 'Email', ctrl: _emailCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 24),

              // Address Section
              const Text('Delivery Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildAddressSelector(),
              const SizedBox(height: 24),

              // Products Section
              const Text('Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (_items.isEmpty)
                Center(
                  child: TextButton(
                    onPressed: _pickProducts,
                    child: const Text('Select Products'),
                  ),
                )
              else
                Column(
                  children: _items.asMap().entries.map((e) {
                    final i = e.key;
                    final it = e.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          // _thumb(it.imageUrl),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Text(it.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                // PricePattern(
                                //   priceText: '${it.price} zł',
                                //   oldPriceText: it.oldPrice != null ? '${it.oldPrice} zł' : '',
                                //   discountText: it.discount,
                                // ),
                                // const SizedBox(height: 4),
                                // Text('Seller: ${it.seller}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => setState(() {
                                  // if (_items[i].quantity > 1) {
                                  //   _items[i] = _items[i].copyWith(quantity: _items[i].quantity - 1);
                                  // } else {
                                  //   _items.removeAt(i);
                                  // }
                                }),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${_items[i].quantity}'),
                              IconButton(
                                onPressed: () => setState(() {
                                  // _items[i] = _items[i].copyWith(quantity: _items[i].quantity + 1);
                                }),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _pickProducts,
                child: const Text('Add More Products'),
              ),
              const SizedBox(height: 24),

              // Promo Code
              const Text('Promo Code', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promoCtrl,
                      decoration: InputDecoration(
                        hintText: 'Enter promo code',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      // Mock apply promo
                      setState(() => _promoDiscount = 10.0);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                    child: const Text('Apply'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Payment Method
              const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('COD'),
                      value: 'COD',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Prepaid'),
                      value: 'PREPAID',
                      groupValue: _paymentMethod,
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Summary
              const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              // _summaryRow('Subtotal', '${_subtotal.toStringAsFixed(2)} zł'),
              _summaryRow('Promo Discount', '-${_promoDiscount.toStringAsFixed(2)} zł'),
              _summaryRow('Shipping', 'Free'),
              const Divider(),
              // _summaryRow('Grand Total', '${_grandTotal.toStringAsFixed(2)} zł', bold: true),
              // _summaryRow('Savings', '${_totalSavings.toStringAsFixed(2)} zł', bold: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumb(String url) {
    final radius = BorderRadius.circular(8);
    Widget? child;
    if (url.startsWith('http')) {
      child = ClipRRect(
        borderRadius: radius,
        child: Image.network(
          url,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _thumbPlaceholder(),
        ),
      );
    } else {
      // Treat as asset path by default
      child = ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          url,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _thumbPlaceholder(),
        ),
      );
    }
    return SizedBox(width: 56, height: 56, child: child);
  }

  Widget _thumbPlaceholder() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: const Icon(Icons.image_not_supported, color: Colors.black26, size: 20),
    );
  }

  // Address selector UI similar to Add Product screen
  Widget _buildAddressSelector() {
    final user = _selectedAddressUser;
    final addressText = user == null
        ? ''
        : [
            '${(user.firstName ?? '').trim()} ${(user.lastName ?? '').trim()}'.trim(),
            if ((user.phone ?? '').isNotEmpty) user.phone!,
            [
              user.address ?? '',
              user.city ?? '',
              user.state ?? '',
              user.pinCode ?? '',
            ].where((e) => e.toString().trim().isNotEmpty).join(', '),
          ].where((e) => e.toString().trim().isNotEmpty).join('\n');

    final lines = addressText.split('\n').length;
    final maxLines = lines.clamp(1, 3);

    return InkWell(
      onTap: _chooseAddress,
      child: IgnorePointer(
        child: TextField(
          controller: TextEditingController(text: addressText),
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: 'Select Address',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            suffixIcon: Icon(Icons.chevron_right, color: Colors.grey[600]),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          readOnly: true,
          style: const TextStyle(color: Colors.black),
        ),
      ),
    );
  }

  Widget _input({required String label, required TextEditingController ctrl, TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(color: Colors.black87, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
          Text(v, style: TextStyle(color: Colors.black, fontWeight: bold ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
  }
}