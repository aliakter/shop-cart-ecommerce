import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_bloc.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_event.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_state.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/order/order_event.dart';
import 'package:shop_cart/components/cart_item_tile.dart';
import 'package:shop_cart/models/cart_get_response.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/add_to_cart/coupons_screen.dart';
import 'package:shop_cart/screens/address/choose_address_selection_screen.dart';
import 'package:shop_cart/screens/orders/orders_screen.dart';

class AddToCartScreen extends StatefulWidget {
  const AddToCartScreen({super.key});

  @override
  State<AddToCartScreen> createState() => _AddToCartScreenState();
}

class _AddToCartScreenState extends State<AddToCartScreen> {
  User? _selectedAddress;
  String? _selectedPayment = "Cash on Delivery";

  @override
  void initState() {
    super.initState();
    context.read<AddToCartBloc>().add(FetchCartItems());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: BlocBuilder<AddToCartBloc, AddToCartState>(
          builder: (context, state) {
            return Text(
              "Bag(${state.rawItems.length})",
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            );
          },
        ),
      ),
      body: BlocBuilder<AddToCartBloc, AddToCartState>(
        builder: (context, state) {
          if (state.rawItems.isEmpty) {
            return const Center(child: Text("Your bag is empty"));
          }
          return Column(
            children: [
              SizedBox(
                height: 550,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Product list...
                      ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: state.rawItems.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final item = state.rawItems[index];

                          return CartItemTile(
                            item: item,
                            onIncrease: () => context.read<AddToCartBloc>().add(UpdateQuantity(
                              item,
                              item.quantity + 1,
                            )),
                            onDecrease: () {
                              if (item.quantity > 1) {
                                context.read<AddToCartBloc>().add(DecreaseQuantity(
                                  item,
                                  item.quantity - 1,
                                ));
                              } else {
                                context.read<AddToCartBloc>().add(RemoveItem(item));
                              }
                            },
                            onRemove: () => context.read<AddToCartBloc>().add(RemoveItem(item)),
                          );
                        },
                      ),

                      const SizedBox(height: 10),

                      // ✅ Address section (if selected)
                      if (_selectedAddress != null)
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${_selectedAddress!.firstName} ${_selectedAddress!.lastName}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(_selectedAddress!.phone!),
                                    Text(
                                      "${_selectedAddress!.address}, "
                                          "${_selectedAddress!.city}, "
                                          "${_selectedAddress!.state} - ${_selectedAddress!.pinCode}",
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final selected = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                      const ChooseAddressSelectionScreen(),
                                    ),
                                  );
                                  if (selected != null && selected is User) {
                                    setState(() {
                                      _selectedAddress = selected;
                                    });
                                  }
                                },
                                child: const Text("Change"),
                              ),
                            ],
                          ),
                        ),

                      // Coupon section...
                      _buildCouponSection(context),

                      const SizedBox(height: 6),

                      // Price summary...
                      _buildPriceSummary(state),
                      const SizedBox(height: 6),
                      Container(
                        padding: EdgeInsets.only(left: 16, top: 12),
                        color: Colors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Select Payment Method",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 16.0),
                              child: RadioListTile<String>(
                                value: "Cash on Delivery",
                                groupValue: _selectedPayment,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPayment = value;
                                  });
                                },
                                title: const Text("Cash on Delivery"),
                                activeColor: Colors.black,
                              ),
                            ),
                            RadioListTile<String>(
                              value: "prepaid",
                              groupValue: _selectedPayment,
                              onChanged: (value) {
                                setState(() {
                                  _selectedPayment = value;
                                });
                              },
                              title: const Text("Prepaid Payment"),
                              activeColor: Colors.black,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),

              Spacer(),

              // ✅ Bottom button changes text based on address selection
              _buildBottomButton(state),
            ],
          );
        },
      ),
    );
  }

  // -----------------------------
  // Helper widget for cart items
  // -----------------------------
  Widget _buildCartItem(BuildContext context, CartItemData item) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(item.product.name, height: 80, width: 80, fit: BoxFit.cover),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "Sold by: ${item.product.vendor.storeName}",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                // if (item.color != null && item.size != null)
                  Text(
                    "Color: Green • Size: L",
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      "${item.product.price} ₹",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (item.product.discountedPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        "${item.product.discountedPrice} ₹",
                        style: const TextStyle(
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                    if (item.product.discountedPrice != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        "${item.product.discountedPrice} OFF",
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                // Quantity selector...
                Container(
                  width: 110,
                  height: 30,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black26),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 12),
                        onPressed: () {
                          if (item.quantity > 1) {
                            context.read<AddToCartBloc>().add(UpdateQuantity(
                            item,
                            item.quantity - 1,
                            ));
                          } else {
                            // Remove the item from the cart if quantity is 1
                            context.read<AddToCartBloc>().add(RemoveItem(item));
                          }
                        },
                      ),
                      Text(
                        '${item.quantity}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 12),
                        onPressed: () {
                          context.read<AddToCartBloc>().add(UpdateQuantity(
                            item,
                            item.quantity + 1,
                          ));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              context.read<AddToCartBloc>().add(RemoveItem(item));
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // Coupon section
  // -----------------------------
  Widget _buildCouponSection(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Apply Coupon Code",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CouponsScreen()),
                  );
                },
                child: const Text(
                  "View Coupons",
                  style: TextStyle(
                    color: Color.fromARGB(255, 133, 27, 204),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            decoration: InputDecoration(
              hintText: 'Choose coupon',
              hintStyle: const TextStyle(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.grey, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // Price summary
  // -----------------------------
  Widget _buildPriceSummary(AddToCartState state) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Price Details",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          _priceRow("Bag-Total", "${state.bagTotal.toStringAsFixed(2)} ₹"),
          _priceRow(
            "Bag Discount",
            "${state.bagDiscount.toStringAsFixed(2)} ₹",
            isDiscount: true,
          ),
          _priceRow("Shipping Fee", "Free", isFreeShipping: true),
          const Divider(),
          _priceRow(
            "Grand Total",
            "${state.totalPrice.toStringAsFixed(2)} ₹",
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
      String label,
      String value, {
        bool isDiscount = false,
        bool isFreeShipping = false,
        bool isBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? Colors.grey : Colors.black,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? Colors.grey : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // Bottom button
  // -----------------------------
  Widget _buildBottomButton(AddToCartState state) {
    return BlocBuilder<AddToCartBloc, AddToCartState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        "${state.totalPrice.toStringAsFixed(2)} ₹",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                          decorationThickness: 1.2,
                          // thinner line
                          decorationStyle: TextDecorationStyle.solid,
                          height: 1.3, // increases line height (adds a gap)
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 140,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () async {
                        if (_selectedAddress == null) {
                          final selected = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChooseAddressSelectionScreen(),
                            ),
                          );
                          if (selected != null) {
                            setState(() => _selectedAddress = selected);
                          }
                        } else {
                          // Create order through BLoC
                          context.read<OrderBloc>().add(
                            CreateOrder(
                              items: state.rawItems,
                              address: _selectedAddress!,
                              paymentMethod: _selectedPayment!,
                            ),
                          );

                          // Clear cart
                          context.read<AddToCartBloc>().add(ClearCart());

                          // Navigate to OrdersScreen
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrdersScreen(),
                            ),
                          );
                        }
                      },
                      child: Text(
                        _selectedAddress == null ? "Continue" : "Confirm Order",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 6, // thickness of divider
                  width: 160, // custom width
                  decoration: BoxDecoration(
                    color: Colors.black, // color
                    borderRadius: BorderRadius.circular(3), // rounded corners
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
