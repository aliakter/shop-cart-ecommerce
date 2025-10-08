import 'package:flutter/material.dart';
import 'package:shop_cart/models/tagged_product.dart';

class TagProductsScreen extends StatefulWidget {
  const TagProductsScreen({super.key});

  @override
  State<TagProductsScreen> createState() => _TagProductsScreenState();
}

class _TagProductsScreenState extends State<TagProductsScreen> {
  // Demo product grid; replace with your real data fetch
  final List<TaggedProduct> _all = const [
    TaggedProduct(id: '1', title: 'Women Fashion', imageAsset: 'assets/images/women.jpg', price: '59.95', oldPrice: '79.95'),
    TaggedProduct(id: '2', title: 'Casual Shoes', imageAsset: 'assets/images/shoes.webp', price: '40', oldPrice: '55'),
    TaggedProduct(id: '3', title: 'Casual Shirt', imageAsset: 'assets/images/shirt.webp', price: '49', oldPrice: '65'),
    TaggedProduct(id: '4', title: 'Perfume Collection', imageAsset: 'assets/images/perfumes.webp', price: '39', oldPrice: '49'),
    TaggedProduct(id: '5', title: 'Men Fashion', imageAsset: 'assets/images/men.jpg', price: '29', oldPrice: '39'),
    TaggedProduct(id: '6', title: 'For You – Women Shopping', imageAsset: 'assets/images/for-you.jpg', price: '35', oldPrice: '45'),
  ];

  // Maintain selection in chosen order
  final Map<String, TaggedProduct> _selectedMap = {};
  final List<TaggedProduct> _selectedList = [];

  void _toggle(TaggedProduct p) {
    setState(() {
      if (_selectedMap.containsKey(p.id)) {
        _selectedMap.remove(p.id);
        _selectedList.removeWhere((e) => e.id == p.id);
      } else {
        _selectedMap[p.id] = p;
        _selectedList.add(p);
      }
    });
  }

  void _clearAll() {
    setState(() {
      _selectedMap.clear();
      _selectedList.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Opolium'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: Icon(Icons.search),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.65,
              ),
              itemCount: _all.length,
              itemBuilder: (context, i) {
                final p = _all[i];
                final bool isSelected = _selectedMap.containsKey(p.id);
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                   
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(p.imageAsset, fit: BoxFit.cover),
                             
                              Positioned.fill(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(onTap: () => _toggle(p)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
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
                                Text('₹${p.price}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                const SizedBox(width: 6),
                                if (p.discountPercent != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    child: Text('-${p.discountPercent}%', style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Tag/Tagged button below price with dynamic style
                            InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => _toggle(p),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.black : Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.black, width: 1.5),
                                ),
                                child: Center(
                                  child: Text(
                                    isSelected ? 'Tagged' : 'Tag',
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_selectedList.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Tagged (${_selectedList.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      TextButton(onPressed: _clearAll, child: const Text('Clear')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 64,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedList.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final item = _selectedList[i];
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(item.imageAsset, height: 64, width: 64, fit: BoxFit.cover),
                            ),
                            Positioned(
                              right: -8,
                              top: -8,
                              child: IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => _toggle(item),
                              ),
                            )
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, List<TaggedProduct>.from(_selectedList)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: const StadiumBorder()),
                      child: const Text('Confirm',style: TextStyle(color: Colors.white),),
                    ),
                  )
                ],
              ),
            ),
        ],
      ),
    );
  }
}
