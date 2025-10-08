import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/cart_bloc.dart';
import 'package:shop_cart/screens/add_to_cart/add_to_cart_screen.dart';

class CommonCartForAllScreen extends StatefulWidget {
  const CommonCartForAllScreen({super.key});

  @override
  State<CommonCartForAllScreen> createState() => _CommonCartForAllScreenState();
}

class _CommonCartForAllScreenState extends State<CommonCartForAllScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        return Stack(
          children: [
            IconButton(
              icon: Icon(Icons.shopping_bag_outlined, color: Colors.black),
              tooltip: "View Cart",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddToCartScreen()),
                );
              },
            ),
            if (state.totalItems > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${state.totalItems}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    // BlocBuilder<AddToCartBloc, AddToCartState>(
    //   builder: (context, cartState) {
    //     return Stack(
    //       clipBehavior: Clip.none,
    //       children: [
    //         IconButton(
    //           icon: const Icon(Icons.shopping_bag_outlined,
    //               color: Colors.black),
    //           onPressed: () {
    //             Navigator.push(
    //               context,
    //               MaterialPageRoute(builder: (_) => AddToCartScreen()),
    //             );
    //           },
    //         ),
    //         if (cartState.rawItems.isNotEmpty)
    //           Positioned(
    //             right: 8,
    //             top: 8,
    //             child: Container(
    //               padding: const EdgeInsets.all(2),
    //               decoration: BoxDecoration(
    //                 color: Colors.black,
    //                 borderRadius: BorderRadius.circular(8),
    //               ),
    //               constraints:
    //               const BoxConstraints(minWidth: 16, minHeight: 16),
    //               child: Text(
    //                 cartState.rawItems.length.toString(),
    //                 style: const TextStyle(
    //                   color: Colors.white,
    //                   fontSize: 10,
    //                 ),
    //                 textAlign: TextAlign.center,
    //               ),
    //             ),
    //           ),
    //       ],
    //     );
    //   },
    // ),
  }
}
