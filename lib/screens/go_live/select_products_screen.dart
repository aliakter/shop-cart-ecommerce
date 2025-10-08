import 'package:flutter/material.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class SelectProductsScreen extends StatefulWidget {
  final List<Deal> initialSelected;
  const SelectProductsScreen({super.key, this.initialSelected = const []});

  @override
  State<SelectProductsScreen> createState() => _SelectProductsScreenState();
}

class _SelectProductsScreenState extends State<SelectProductsScreen> {
  final _repo = HomeRepository();
  final Map<String, Deal> _selected = {};
  late Future<List<Deal>> _futureDeals;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    for (final d in widget.initialSelected) {
      _selected[d.id] = d;
    }
    _futureDeals = _load();
  }

  Future<List<Deal>> _load() async {
    final a = await _repo.fetchTopDeals();
    final b = await _repo.fetchNewArrivals();
    return [...a, ...b];
  }

  void _toggle(Deal d) {
    setState(() {
      if (_selected.containsKey(d.id)) {
        _selected.remove(d.id);
      } else {
        _selected[d.id] = d;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<Deal>>(
        future: _futureDeals,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          final query = _searchQuery.toLowerCase();
          final filtered = data.where((d) {
            final name = d.name.toLowerCase();
            final brand = (d.seller?.isNotEmpty == true ? d.seller! : (d.category?.toString() ?? '')).toLowerCase();
            return name.contains(query) || brand.contains(query);
          }).toList();
          return SafeArea(
            child: Column(
              children: [
                // Header like a rounded sheet with centered title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context, _selected.values.toList()),
                        icon: const Icon(Icons.close),
                      ),
                      const Expanded(
                        child: Text(
                          'Products in Opolium',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 48), // balance close button space
                    ],
                  ),
                ),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    decoration: InputDecoration(
                      hintText: "Search",
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: EdgeInsets.all(0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (_selected.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.grey[100],
                    child: Text('Selected: ${_selected.length}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final d = filtered[i];
                      final selected = _selected.containsKey(d.id);
                      final brand = (d.seller?.isNotEmpty == true) ? d.seller! : (d.category?.toString() ?? 'Brand');
                      return InkWell(
                        onTap: () => _toggle(d),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  d.imageUrl,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              // details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      brand.toUpperCase(),
                                      style: const TextStyle(fontSize: 11, color: Colors.grey, letterSpacing: 0.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      d.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        PricePattern(
                                          priceText: d.price,
                                          oldPriceText: d.oldPrice,
                                          discountText: d.discount,
                                        ),
                                        
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // checkbox style
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: selected ? Colors.black : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.black, width: 1.5),
                                ),
                                child: selected
                                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom pill button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(context, _selected.values.toList()),
                          child: const Text('Add Products', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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
    );
  }
}