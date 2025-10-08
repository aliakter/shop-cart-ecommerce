import 'package:flutter/material.dart';
import 'package:shop_cart/models/cart_get_response.dart';

class CartItemTile extends StatelessWidget {
  final CartItemData item;
  final bool showQuantityControls;
  final void Function()? onIncrease;
  final void Function()? onDecrease;
  final void Function()? onRemove;
  final bool isCartScreen;

  const CartItemTile({
    super.key,
    required this.item,
    this.showQuantityControls = true,
    this.onIncrease,
    this.onDecrease,
    this.onRemove,
    this.isCartScreen = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(item.product.images.first,
                width: 80, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
               if(isCartScreen) const SizedBox(height: 4),
                Row(
                  children: [
                    Text("₹ ${item.product.price}",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  //  if (item.oldPrice != null) ...[
                      const SizedBox(width: 6),
                      Text("₹ ${item.product.discountedPrice} ",
                          style: const TextStyle(
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough)),
                  //  ],
                    if (item.product.discountedPrice != null) ...[
                      const SizedBox(width: 4),
                      Text("${item.product.discountedPrice} OFF",
                          style: const TextStyle(color: Colors.green, fontSize: 13)),
                    ]
                  ],
                ),
                if(isCartScreen) const SizedBox(height: 4),
              
                  Text("Color: Green • Size: L",
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
              if(isCartScreen) const SizedBox(height: 4),
                if (showQuantityControls)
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
                          onPressed: onDecrease,
                        ),
                        Text('${item.quantity}', style: const TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add, size: 12),
                          onPressed: onIncrease,
                        ),
                      ],
                    ),
                  )
                else
                  Text("Quantity: ${item.quantity}",
                      style: const TextStyle(fontSize: 14, color: Colors.grey)),
                if(isCartScreen) const SizedBox(height: 4),
                Text("Sold by: ${item.product.vendor.storeName}",
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          if (showQuantityControls && onRemove != null)
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline),
            )
        ],
      ),
    );
  }
}
