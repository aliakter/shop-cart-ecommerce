import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/order/order_state.dart';
import 'package:shop_cart/screens/add_to_cart/common_cart_for_all_screen.dart';
import 'package:shop_cart/screens/orders/add_review_page.dart';
import 'order_details_screen.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderCreatedSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Order ${state.order.id} placed successfully!')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: AppBar(
            backgroundColor: Colors.white,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    "Orders",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                CommonCartForAllScreen(),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 8,
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search Orders',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[200],
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showTimeFilterSheet(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE0E0E0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.tune, color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, orderIndex) {
                  // final order = orders[orderIndex];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Header - Clicking this shows all products
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsScreen(
                              orderId: "1",
                              showAllProducts: true,
                            ),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          width: double.infinity,
                          color: Colors.grey[100],
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "ORDER NO: 496494944",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                  ),
                                  const SizedBox(height: 2),
                                  // Text(
                                  //   "Order On ${DateFormat('dd MMM yyyy hh:mm a').format(order.date)} · ${order.items.length} Product${order.items.length > 1 ? 's' : ''}",
                                  //   style: const TextStyle(
                                  //       fontSize: 12, color: Colors.grey),
                                  // ),
                                ],
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Product List - Clicking individual items shows just that product
                      ListView.builder(
                        itemCount: transitStatus.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final status = transitStatus[index];
                          // delivered হলে demoOrders থেকে rating fetch করব
                          Order? deliveredOrder;
                          if (status.toLowerCase() == "delivered") {
                            deliveredOrder = demoOrders.firstWhere(
                                  (order) => order.status == OrderStatus.delivered,
                              orElse: () => demoOrders.first,
                            );
                          }

                          return Column(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OrderDetailsScreen(
                                        orderId: "656564",
                                        productId: "orderItem.name", // Using name as identifier
                                        showAllProducts: false,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 5,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                  margin: const EdgeInsets.only(left: 12, right: 12, top: 2),
                                  child: Column(
                                    children: [
                                      SizedBox(height: 4),
                                      // if (status.toLowerCase() == "delivered" && deliveredOrder != null)
                                      Padding(
                                        padding: const EdgeInsets.only(left: 10),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(status[0].toUpperCase() + status.substring(1), style: TextStyle(fontSize: 14, color: getStatusColor(status), fontWeight: FontWeight.w500)),
                                                Text("On Fri, 23 July"),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // uncomment korte hobe Ali Akter
                                          Expanded(
                                            child: Container(
                                              color: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Image.asset("assets/images/men.jpg",
                                                        width: 80, height: 90, fit: BoxFit.cover),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text("Fabrilife Mens Premium T-shirt",
                                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                                                        // if(isCartScreen) const SizedBox(height: 4),
                                                        Row(
                                                          children: [
                                                            Text("₹ 1200",
                                                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                                            //  if (item.oldPrice != null) ...[
                                                            const SizedBox(width: 6),
                                                            Text("₹ 1350",
                                                                style: const TextStyle(
                                                                    color: Colors.grey,
                                                                    decoration: TextDecoration.lineThrough)),
                                                            //  ],
                                                            // if (orderItem.oldPrice != null) ...[
                                                              const SizedBox(width: 4),
                                                              Text("70 OFF",
                                                                  style: const TextStyle(color: Colors.green, fontSize: 13)),
                                                            // ]
                                                          ],
                                                        ),
                                                        // if(isCartScreen) const SizedBox(height: 4),

                                                        Text("Color: Green • Size: L",
                                                            style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                                        // // if(isCartScreen) const SizedBox(height: 4),
                                                        // if (showQuantityControls)
                                                        // Container(
                                                        //   width: 110,
                                                        //   height: 30,
                                                        //   decoration: BoxDecoration(
                                                        //     border: Border.all(color: Colors.black26),
                                                        //     borderRadius: BorderRadius.circular(30),
                                                        //   ),
                                                        //   child: Row(
                                                        //     children: [
                                                        //       IconButton(
                                                        //         icon: const Icon(Icons.remove, size: 12),
                                                        //         onPressed: () {},
                                                        //       ),
                                                        //       Text('1', style: const TextStyle(fontSize: 16)),
                                                        //       IconButton(
                                                        //         icon: const Icon(Icons.add, size: 12),
                                                        //         onPressed: () {},
                                                        //       ),
                                                        //     ],
                                                        //   ),
                                                        // )
                                                        // else
                                                          Text("Quantity: 1",
                                                              style: const TextStyle(fontSize: 14, color: Colors.grey)),
                                                        // if(isCartScreen) const SizedBox(height: 4),
                                                        Text("Sold by: Seller A",
                                                            style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                                      ],
                                                    ),
                                                  ),
                                                  // if (showQuantityControls && onRemove != null)
                                                  // IconButton(
                                                  //   onPressed: () {},
                                                  //   icon: const Icon(Icons.delete_outline),
                                                  // )
                                                ],
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                      if (status.toLowerCase() == "delivered" && deliveredOrder != null)
                                      Column(
                                        children: [
                                          Container(
                                            margin: EdgeInsets.only(left: 8, right: 8),
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius: BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(Icons.fiber_manual_record, size: 12,),
                                                SizedBox(width: 10),
                                                Text(
                                                  "Exchange/Return window closed on Fri, 30 July",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 5),
                                          Container(
                                            margin: EdgeInsets.only(left: 8, right: 8),
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(6),
                                                bottomRight: Radius.circular(6),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    RatingBar.builder(
                                                      initialRating: 0.0, // null safe
                                                      minRating: 0.5,
                                                      direction: Axis.horizontal,
                                                      allowHalfRating: true, // ✅ Half star support
                                                      itemCount: 5,
                                                      itemSize: 32,
                                                      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                                                      itemBuilder: (context, _) => const Icon(
                                                        Icons.star,
                                                        color: Colors.amber,
                                                      ),
                                                      onRatingUpdate: (rating) {
                                                        setState(() {
                                                          // orderItem.rating = rating;
                                                        });
                                                        debugPrint("User rated {orderItem.rating} stars for {orderItem.productName}");
                                                      },
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (_) => const AddReviewPage(),
                                                          ),
                                                        );
                                                      },
                                                      child: Text(
                                                        "Write Review",
                                                        style: TextStyle(
                                                          color: Colors.pink.shade500,
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height: 10),
                                                Text("Rate & Review", style: TextStyle(color: Colors.black)),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 8),
                            ],
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
//               BlocBuilder<OrderBloc, OrderState>(
//                 builder: (context, state) {
//                   if (state is OrderLoading) {
//                     return const Center(child: CircularProgressIndicator());
//                   } else if (state is OrdersLoaded) {
//                     final orders = state.orders;
//                     return
//                    // orders_screen.dart (modified part)
// ListView.builder(
//   itemCount: orders.length,
//   itemBuilder: (context, orderIndex) {
//     final order = orders[orderIndex];
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Order Header - Clicking this shows all products
//         GestureDetector(
//           onTap: () => Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => OrderDetailsScreen(
//                 orderId: order.id,
//                 showAllProducts: true,
//               ),
//             ),
//           ),
//           child: Container(
//             padding: const EdgeInsets.all(12),
//             width: double.infinity,
//             color: Colors.grey[100],
//             child: Row(
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "ORDER NO: ${order.id}",
//                       style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 14),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       "Order On ${DateFormat('dd MMM yyyy hh:mm a').format(order.date)} · ${order.items.length} Product${order.items.length > 1 ? 's' : ''}",
//                       style: const TextStyle(
//                           fontSize: 12, color: Colors.grey),
//                     ),
//                   ],
//                 ),
//                 const Spacer(),
//                 const Icon(
//                   Icons.chevron_right,
//                   color: Colors.grey,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         // Product List - Clicking individual items shows just that product
//         ListView.builder(
//           itemCount: 10,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemBuilder: (context, index) {
//             final orderItem = order.items[index];
//             return GestureDetector(
//               onTap: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => OrderDetailsScreen(
//                     orderId: order.id,
//                     productId: orderItem.name, // Using name as identifier
//                     showAllProducts: false,
//                   ),
//                 ),
//               ),
//               child: Container(
//                 color: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 4),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//
//                     // uncomment korte hobe Ali Akter
//                     Expanded(
//                       child: Container(
//                         color: Colors.white,
//                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: Image.asset("assets/images/men.jpg",
//                                   width: 80, height: 80, fit: BoxFit.cover),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text("orderItem.name",
//                                       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
//                                   // if(isCartScreen) const SizedBox(height: 4),
//                                   Row(
//                                     children: [
//                                       Text("₹ ${orderItem.price}",
//                                           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                                       //  if (item.oldPrice != null) ...[
//                                       const SizedBox(width: 6),
//                                       Text("₹ ${orderItem.oldPrice} ",
//                                           style: const TextStyle(
//                                               color: Colors.grey,
//                                               decoration: TextDecoration.lineThrough)),
//                                       //  ],
//                                       if (orderItem.oldPrice != null) ...[
//                                         const SizedBox(width: 4),
//                                         Text("${orderItem.oldPrice} OFF",
//                                             style: const TextStyle(color: Colors.green, fontSize: 13)),
//                                       ]
//                                     ],
//                                   ),
//                                   // if(isCartScreen) const SizedBox(height: 4),
//
//                                   Text("Color: Green • Size: L",
//                                       style: const TextStyle(color: Colors.grey, fontSize: 13)),
//                                   // // if(isCartScreen) const SizedBox(height: 4),
//                                   // if (showQuantityControls)
//                                     Container(
//                                       width: 110,
//                                       height: 30,
//                                       decoration: BoxDecoration(
//                                         border: Border.all(color: Colors.black26),
//                                         borderRadius: BorderRadius.circular(30),
//                                       ),
//                                       child: Row(
//                                         children: [
//                                           IconButton(
//                                             icon: const Icon(Icons.remove, size: 12),
//                                             onPressed: () {},
//                                           ),
//                                           Text('${orderItem.quantity}', style: const TextStyle(fontSize: 16)),
//                                           IconButton(
//                                             icon: const Icon(Icons.add, size: 12),
//                                             onPressed: () {},
//                                           ),
//                                         ],
//                                       ),
//                                     )
//                                   // else
//                                   //   Text("Quantity: ${orderItem.quantity}",
//                                   //       style: const TextStyle(fontSize: 14, color: Colors.grey)),
//                                   // if(isCartScreen) const SizedBox(height: 4),
//                                   // Text("Sold by: ${item.product.vendor.storeName}",
//                                   //     style: const TextStyle(color: Colors.grey, fontSize: 13)),
//                                 ],
//                               ),
//                             ),
//                             // if (showQuantityControls && onRemove != null)
//                               IconButton(
//                                 onPressed: () {},
//                                 icon: const Icon(Icons.delete_outline),
//                               )
//                           ],
//                         ),
//                       ),
//                     ),
//                     const Icon(
//                       Icons.chevron_right,
//                       color: Colors.grey,
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         )
//       ],
//     );
//   },
// );
//
//                   } else if (state is OrderError) {
//                     return Center(child: Text(state.message));
//                   }
//                   return const SizedBox.shrink();
//                 },
//               ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTimeFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        int selectedValue = 0; // 0 = none, 1 = Last 30 Days, etc.

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Time filter",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Last 30 Days"),
                    value: 1,
                    groupValue: selectedValue,
                    activeColor: Colors.black,
                    onChanged: (val) {
                      setState(() => selectedValue = val!);
                    },
                  ),
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Last 6 months"),
                    value: 2,
                    groupValue: selectedValue,
                    activeColor: Colors.black,
                    onChanged: (val) {
                      setState(() => selectedValue = val!);
                    },
                  ),
                  RadioListTile<int>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("2025"),
                    value: 3,
                    groupValue: selectedValue,
                    activeColor: Colors.black,
                    onChanged: (val) {
                      setState(() => selectedValue = val!);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: Apply filter logic here
                      },
                      child: const Text(
                        "Apply",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: 6,
                      width: 160,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
/*
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.white,
          titleSpacing: 0,
          title: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
              IconButton(
                icon: const Icon(Icons.home_outlined, color: Colors.black),
                onPressed: () {},
              ),
              const Expanded(
                child: Text(
                  "Orders",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined,
                        color: Colors.black),
                    onPressed: () {},
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: const Text(
                        "3",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                SizedBox(
                  width: 295,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Orders',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8,),
               GestureDetector(
  onTap: () => _showTimeFilterSheet(context),
  child: Container(
    padding: const EdgeInsets.all(8),
    decoration: const BoxDecoration(
      color: Color(0xFFE0E0E0),
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.tune, color: Colors.grey),
  ),
),


              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) {
                if (state is OrderLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is OrdersLoaded) {
                  final orders = state.orders;
                  return ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, orderIndex) {
                      final order = orders[orderIndex];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderDetailsScreen(order: order),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Order Header
                            Container(
                              padding: const EdgeInsets.all(12),
                              width: double.infinity,
                              color: Colors.grey[100],
                              child: Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "ORDER NO: ${order.id}",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                   const SizedBox(height: 2),
                                  Text(
                                    "Order On ${DateFormat('dd MMM yyyy hh:mm a').format(order.date)} · ${order.items.length} Product${order.items.length > 1 ? 's' : ''}",
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                                               
                                    ],
                                  ),
                               Spacer(),
                               const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Product List
                           ListView.builder(
                        itemCount: order.items.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final orderItem = order.items[index];
                                                
                          return GestureDetector(
                            onTap: () {
                              // Navigate to a product details screen or whatever you want
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrderDetailsScreen(order: order),
                                ),
                              );
                            },
                            child: Container(
                              color: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child:
                               Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child:
                                     CartItemTile(
                                      isCartScreen: false,
  item: CartItem(
    name: orderItem.name,
    imageUrl: orderItem.imageUrl,
    price: orderItem.price,
    oldPrice: orderItem.oldPrice,
    discount: orderItem.discount,
    seller: orderItem.seller,
    color: (orderItem.color != null && orderItem.color.isNotEmpty)
        ? orderItem.color
        : 'N/A', // or '—' or 'No Color'
    size: (orderItem.size != null && orderItem.size.isNotEmpty)
        ? orderItem.size
        : 'N/A',
    quantity: orderItem.quantity,
  ),
  showQuantityControls: false,
),

                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                                                )
                                                
                          ],
                        ),
                      );
                    },
                  );
                } else if (state is OrderError) {
                  return Center(child: Text(state.message));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

 void _showTimeFilterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      int selectedValue = 0; // 0 = none, 1 = Last 30 Days, etc.

      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Time filter",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Last 30 Days"),
                  value: 1,
                  groupValue: selectedValue,
                  activeColor: Colors.black,
                  onChanged: (val) {
                    setState(() => selectedValue = val!);
                  }, 
                ),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Last 6 months"),
                  value: 2,
                  groupValue: selectedValue,
                  activeColor: Colors.black,
                  onChanged: (val) {
                    setState(() => selectedValue = val!);
                  },
                ),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("2025"),
                  value: 3,
                  groupValue: selectedValue,
                  activeColor: Colors.black,
                  onChanged: (val) {
                    setState(() => selectedValue = val!);
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Apply filter logic here
                    },
                    child: const Text(
                      "Apply",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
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
)
              ],
            ),
          );
        },
      );
    },
  );
}


}
*/

enum OrderStatus {
  processing,
  inTransit,
  delivered,
  cancelled,
  returnRequestCreated,
  returnRequestCancelled,
  refundCredited,
}

class Order {
  final String id;
  final String productName;
  final double price;
  final OrderStatus status;
  double rating; // mutable

  Order({
    required this.id,
    required this.productName,
    required this.price,
    required this.status,
    this.rating = 0.0,
  });
}

Color getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case "processing":
      return Colors.orange;
    case "intransit":
      return Colors.blue;
    case "delivered":
      return Colors.green;
    case "cancelled":
      return Colors.red;
    case "returnrequestcreated":
      return Colors.purple;
    case "returnrequestcancelled":
      return Colors.grey;
    case "refundcredited":
      return Colors.teal;
    default:
      return Colors.black;
  }
}

extension OrderStatusText on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.processing:
        return "Processing";
      case OrderStatus.inTransit:
        return "In Transit";
      case OrderStatus.delivered:
        return "Delivered";
      case OrderStatus.cancelled:
        return "Cancelled";
      case OrderStatus.returnRequestCreated:
        return "Return Request Created";
      case OrderStatus.returnRequestCancelled:
        return "Return Request Cancelled";
      case OrderStatus.refundCredited:
        return "Refund Credited";
    }
  }
}

final List<Order> demoOrders = [
  Order(id: "3", productName: "Shoes", price: 2000, status: OrderStatus.delivered, rating: 4.0),
  Order(id: "5", productName: "Shoes", price: 2000, status: OrderStatus.cancelled, rating: 4.0),
  Order(id: "4", productName: "Shoes", price: 2000, status: OrderStatus.inTransit, rating: 4.0),
  Order(id: "1", productName: "Shoes", price: 2000, status: OrderStatus.refundCredited, rating: 4.0),
  Order(id: "8", productName: "Shoes", price: 2000, status: OrderStatus.processing, rating: 4.0),
  Order(id: "8", productName: "Shoes", price: 2000, status: OrderStatus.returnRequestCancelled, rating: 4.0),
  Order(id: "8", productName: "Shoes", price: 2000, status: OrderStatus.returnRequestCreated, rating: 4.0),
];

final List<String> transitStatus = [
  "processing",
  "inTransit",
  "delivered",
  "cancelled",
  "returnRequestCreated",
  "returnRequestCancelled",
  "refundCredited",
];