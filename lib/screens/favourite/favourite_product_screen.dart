import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/favourite/favourite_products_bloc.dart';
import 'package:shop_cart/components/loading_indicator.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import '../../blocs/favourite/favourite_products_event.dart';
import '../../blocs/favourite/favourite_products_state.dart';
import '../../models/favourite_product_response.dart';
import '../single_category/product_detail_screen.dart';

class FavouriteProductScreen extends StatefulWidget {
  const FavouriteProductScreen({super.key});

  @override
  State<FavouriteProductScreen> createState() => _FavouriteProductScreenState();
}

class _FavouriteProductScreenState extends State<FavouriteProductScreen> {
  String? _authToken;

  @override
  void initState() {
    super.initState();
    context.read<FavouriteProductsBloc>().add(ResetFavouriteProducts());
    context.read<FavouriteProductsBloc>().add(FetchFavouriteProductsData());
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
    context.read<FavouriteProductsBloc>().add(ToggleFavoriteEvent(product.id));
  }

  Future<void> _onRefresh() async {
    context.read<FavouriteProductsBloc>().add(FetchFavouriteProductsData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Wishlist",
          style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: BlocBuilder<FavouriteProductsBloc, FavouriteProductsState>(
        builder: (context, state) {
          if (state is FavouriteProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FavouriteProductsError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                ],
              ),
            );
          }

          if (state is FavouriteProductsLoaded) {
            final items = state.favouriteProduct;
            if (items.isEmpty) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  children: const [SizedBox(height: 300), Center(child: Text('No favourite products'))],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: GridView.builder(
                padding: const EdgeInsets.all(10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 9,
                  childAspectRatio: 0.52,
                ),
                itemCount: state.favouriteProduct.length,
                itemBuilder: (context, index) {
                  if (index >= items.length) {
                    // Extra loader item
                    return LoadingIndicator(height: 20, width: 20, strokeWidth: 2);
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
                              product.productId,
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
            );
          }
          return Container(); // Fallback
        },
      ),
    );
  }
}
