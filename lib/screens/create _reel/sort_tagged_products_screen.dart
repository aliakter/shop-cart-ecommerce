import 'package:flutter/material.dart';
import 'package:shop_cart/models/tagged_product.dart';

class SortTaggedProductsScreen extends StatefulWidget {
  final List<TaggedProduct> initial;
  const SortTaggedProductsScreen({super.key, required this.initial});

  @override
  State<SortTaggedProductsScreen> createState() => _SortTaggedProductsScreenState();
}

class _SortTaggedProductsScreenState extends State<SortTaggedProductsScreen> {
  late List<TaggedProduct> _items;

  @override
  void initState() {
    super.initState();
    _items = List<TaggedProduct>.from(widget.initial)
      ..shuffle(); // shuffle once when opening the sort screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Sort Products'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              buildDefaultDragHandles: false,
              itemCount: _items.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = _items.removeAt(oldIndex);
                  _items.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final p = _items[index];
                return Container(
                  color: Colors.white,
                  key: ValueKey(p.id),
                 margin: const EdgeInsets.symmetric( vertical: 4),
                   padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(minHeight: 120),
                 
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(p.imageAsset, width: 90, height: 90, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              p.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                if (p.oldPrice != null) ...[
                                  Text(
                                    '₹${p.oldPrice}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text('₹${p.price}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 15)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Icon(Icons.drag_indicator),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, List<TaggedProduct>.from(_items)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: const StadiumBorder()),
                  child:  const Text('Confirm',style: TextStyle(color: Colors.white),),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
