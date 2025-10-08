import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/category_product/category_products_bloc.dart';
import 'package:shop_cart/blocs/category_product/category_products_state.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/screens/add_to_cart/common_cart_for_all_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import '../../blocs/category_product/category_products_event.dart';
import '../../models/category_product_response.dart';
import '../single_category/product_detail_screen.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String categoryName;
  final String categoryId;

  const CategoryProductsScreen({super.key, required this.categoryName, required this.categoryId});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _limit = 10;
  String? _authToken;

  List<Deal> _allProducts = [];
  List<Deal> _displayedProducts = [];
  String _selectedSort = 'None';
  RangeValues? _priceRange;
  double _minPrice = 0;
  double _maxPrice = 10000;
  // Advanced filters (brand/condition intentionally omitted)
  String _selectedCategory = 'All';
  Set<String> _selectedColors = {};
  Set<String> _selectedSizes = {};
  double _minRating = 0.0;
  int _minDiscount = 0;
  bool _returnAvailableOnly = false;
  bool _codOnly = false;
  bool _replaceOnly = false;

  @override
  void initState() {
    super.initState();
    context.read<CategoryProductsBloc>().add(ResetCategoryProducts());
    context.read<CategoryProductsBloc>().add(FetchCategoryProductsData(page: 1, limit: _limit, categoryId: widget.categoryId));
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<CategoryProductsBloc>().state;
        if (state is CategoryProductsLoaded && state.hasMore) {
          final nextPage = state.page + 1;
          context.read<CategoryProductsBloc>().add(FetchCategoryProductsData(page: nextPage, limit: _limit, categoryId: widget.categoryId));
        }
      }
    });
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  void _toggleFavorite(Product product) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please login first to add to favorites"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    context.read<CategoryProductsBloc>().add(ToggleFavoriteEvent(product.id));
  }

  Future<void> _onRefresh() async {
    context.read<CategoryProductsBloc>().add(FetchCategoryProductsData(page: 1, limit: _limit, refresh: true, categoryId: widget.categoryId));
    // wait until loaded or error (simple approach)
    await context.read<CategoryProductsBloc>().stream.firstWhere((s) => s is! CategoryProductsLoading);
  }

  void _applyFiltersAndSort() {
    var filtered = _allProducts.where((p) {
      // price parsing (fallback to 0)
      final price = double.tryParse(p.price ?? '') ?? 0.0;
      if (_priceRange != null) {
        if (price < _priceRange!.start || price > _priceRange!.end) return false;
      }
      // category
      if (_selectedCategory != 'All' && (p.category == null || p.category != _selectedCategory)) return false;
      // color
      if (_selectedColors.isNotEmpty && (p.color == null || !_selectedColors.contains(p.color))) return false;
      // size
      if (_selectedSizes.isNotEmpty && (p.size == null || !_selectedSizes.contains(p.size))) return false;
      // minimum rating
      if ((p.productRating ?? 0) < _minRating) return false;
      // minimum discount
      final disc = int.tryParse(p.discount ?? '') ?? 0;
      if (disc < _minDiscount) return false;
      // availability flags
      if (_returnAvailableOnly && (p.returnAvailable != true)) return false;
      if (_codOnly && (p.codAvailable != true)) return false;
      if (_replaceOnly && (p.replaceAvailable != true)) return false;

      return true;
    }).toList();

    // sort
    if (_selectedSort == 'Price: Low to High') {
      filtered.sort((a, b) => (double.tryParse(a.price ?? '') ?? 0).compareTo(double.tryParse(b.price ?? '') ?? 0));
    } else if (_selectedSort == 'Price: High to Low') {
      filtered.sort((a, b) => (double.tryParse(b.price ?? '') ?? 0).compareTo(double.tryParse(a.price ?? '') ?? 0));
    } else if (_selectedSort == 'Rating: High to Low') {
      filtered.sort((a, b) => (b.productRating ?? 0).compareTo(a.productRating ?? 0));
    }

    setState(() {
      _displayedProducts = filtered;
    });
  }

  void _openSortOptions() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('None'),
              onTap: () => Navigator.pop(ctx, 'None'),
            ),
            ListTile(
              title: const Text('Price: Low to High'),
              onTap: () => Navigator.pop(ctx, 'Price: Low to High'),
            ),
            ListTile(
              title: const Text('Price: High to Low'),
              onTap: () => Navigator.pop(ctx, 'Price: High to Low'),
            ),
            ListTile(
              title: const Text('Rating: High to Low'),
              onTap: () => Navigator.pop(ctx, 'Rating: High to Low'),
            ),
          ],
        ),
      ),
    );
    if (choice != null) {
      setState(() => _selectedSort = choice);
      _applyFiltersAndSort();
    }
  }

  void _openFilterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        // derive facets
        final categories = <String>{'All'}
          ..addAll(_allProducts.map((p) => p.category ?? '').where((c) => c.isNotEmpty));
        final colors = _allProducts.map((p) => p.color ?? '').where((c) => c.isNotEmpty).toSet().toList();
        final sizes = _allProducts.map((p) => p.size ?? '').where((s) => s.isNotEmpty).toSet().toList();

        // temps
        RangeValues tempRange = _priceRange ?? RangeValues(_minPrice, _maxPrice);
        String tempCategory = _selectedCategory;
        final Set<String> tempColors = {..._selectedColors};
        final Set<String> tempSizes = {..._selectedSizes};
        double tempMinRating = _minRating;
        int tempMinDiscount = _minDiscount;
        bool tempReturnOnly = _returnAvailableOnly;
        bool tempCodOnly = _codOnly;
        bool tempReplaceOnly = _replaceOnly;

        return StatefulBuilder(builder: (ctx, setInner) {
          return Padding(
            padding: MediaQuery.of(ctx).viewInsets.add(const EdgeInsets.symmetric(vertical: 12, horizontal: 12)),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        setInner(() {
                          tempRange = RangeValues(_minPrice, _maxPrice);
                          tempCategory = 'All';
                          tempColors.clear();
                          tempSizes.clear();
                          tempMinRating = 0.0;
                          tempMinDiscount = 0;
                          tempReturnOnly = false;
                          tempCodOnly = false;
                          tempReplaceOnly = false;
                        });
                      },
                      child: const Text('Reset'),
                    )
                  ]),
                  const SizedBox(height: 8),
                  const Text('Price Range', style: TextStyle(fontWeight: FontWeight.bold)),
                  RangeSlider(
                    values: tempRange,
                    min: _minPrice,
                    max: _maxPrice <= _minPrice ? _minPrice + 1 : _maxPrice,
                    divisions: 20,
                    labels: RangeLabels('${tempRange.start.round()}', '${tempRange.end.round()}'),
                    onChanged: (v) => setInner(() => tempRange = v),
                  ),
                  const SizedBox(height: 8),
                  const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: tempCategory,
                    items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setInner(() => tempCategory = v ?? 'All'),
                  ),
                  const SizedBox(height: 8),
                  if (colors.isNotEmpty) ...[
                    const Text('Colors', style: TextStyle(fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 8,
                      children: colors.map((c) {
                        final selected = tempColors.contains(c);
                        return FilterChip(
                          label: Text(c),
                          selected: selected,
                          onSelected: (s) => setInner(() => s ? tempColors.add(c) : tempColors.remove(c)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (sizes.isNotEmpty) ...[
                    const Text('Sizes', style: TextStyle(fontWeight: FontWeight.bold)),
                    Wrap(
                      spacing: 8,
                      children: sizes.map((s) {
                        final selected = tempSizes.contains(s);
                        return FilterChip(
                          label: Text(s),
                          selected: selected,
                          onSelected: (sel) => setInner(() => sel ? tempSizes.add(s) : tempSizes.remove(s)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const Text('Minimum Rating', style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: tempMinRating,
                    min: 0,
                    max: 5,
                    divisions: 5,
                    label: tempMinRating.toStringAsFixed(1),
                    onChanged: (v) => setInner(() => tempMinRating = v),
                  ),
                  const SizedBox(height: 8),
                  const Text('Minimum Discount (%)', style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: tempMinDiscount.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    label: '$tempMinDiscount%',
                    onChanged: (v) => setInner(() => tempMinDiscount = v.round()),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Expanded(child: Text('Return available')),
                    Switch(value: tempReturnOnly, onChanged: (v) => setInner(() => tempReturnOnly = v)),
                  ]),
                  Row(children: [
                    const Expanded(child: Text('Cash on delivery')),
                    Switch(value: tempCodOnly, onChanged: (v) => setInner(() => tempCodOnly = v)),
                  ]),
                  Row(children: [
                    const Expanded(child: Text('Replace available')),
                    Switch(value: tempReplaceOnly, onChanged: (v) => setInner(() => tempReplaceOnly = v)),
                  ]),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: () { Navigator.pop(ctx); }, child: const Text('Cancel')),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _priceRange = tempRange;
                            _selectedCategory = tempCategory;
                            _selectedColors = tempColors;
                            _selectedSizes = tempSizes;
                            _minRating = tempMinRating;
                            _minDiscount = tempMinDiscount;
                            _returnAvailableOnly = tempReturnOnly;
                            _codOnly = tempCodOnly;
                            _replaceOnly = tempReplaceOnly;
                          });
                          _applyFiltersAndSort();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        });
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.categoryName,
          style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.search_rounded, color: Colors.grey.shade800),
                onPressed: () {},
              ),
              CommonCartForAllScreen(),
            ],
          ),
        ],
      ),
      body: BlocBuilder<CategoryProductsBloc, CategoryProductsState>(
        builder: (context, state) {
          if (state is CategoryProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CategoryProductsError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 12),
                ],
              ),
            );
          }

          if (state is CategoryProductsLoaded) {
            final items = state.categories;
            if (items.isEmpty) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  children: const [SizedBox(height: 300), Center(child: Text('No products'))],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: Column(
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        TextButton.icon(
                          onPressed: _openSortOptions,
                          icon: Icon(Icons.sort_rounded, size: 18, color: Colors.black),
                          label: const Text("Sort by", style: TextStyle(color: Colors.black)),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        Container(color: Colors.grey.shade300, height: 20, width: 1),
                        TextButton.icon(
                          onPressed: _openFilterSheet,
                          icon: const Icon(Icons.filter_alt_outlined, size: 18, color: Colors.black),
                          label: const Text("Filter", style: TextStyle(color: Colors.black)),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(color: Colors.grey.shade300, height: 1),
                  ),
                  SizedBox(height: 2),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(10),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 9,
                        mainAxisSpacing: 9,
                        childAspectRatio: 0.52,
                      ),
                      itemCount: state.categories.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= items.length) {
                          // Extra loader item
                          return const Center(
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        final product = items[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(singleCatId: product.id, product: {},),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.network(
                                        product.images.first,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 9,
                                        child: GestureDetector(
                                          onTap: () => _toggleFavorite(product),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.9),
                                              shape: BoxShape.circle,
                                            ),
                                            padding: const EdgeInsets.all(6),
                                            child: Icon(
                                              product.isFav ? Icons.favorite : Icons.favorite_border,
                                              color: product.isFav ? Colors.red : Colors.black,
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 16,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(8),
                                              bottomLeft: Radius.circular(8),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.star,
                                                color: Colors.cyan,
                                                size: 14,
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${product.rating.average.toInt().toString()} | ${product.rating.count.toInt().toString()}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 8),
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  PricePattern(
                                    priceText: product.price.toString(),
                                    oldPriceText: "1925",
                                    discountText: product.discountedPrice.toInt().toString(),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Product Id: ${product.productId}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
          return Container(); // Fallback
        },
      ),
    );
  }
}
