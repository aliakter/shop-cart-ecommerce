import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_bloc.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_event.dart';
import 'package:shop_cart/blocs/single_category/single_category_bloc.dart';
import 'package:shop_cart/blocs/single_category/single_category_event.dart';
import 'package:shop_cart/blocs/single_category/single_category_state.dart';
import 'package:shop_cart/components/loading_indicator.dart';
import 'package:shop_cart/models/single_category_response.dart';
import 'package:shop_cart/screens/add_to_cart/add_to_cart_screen.dart';
import 'package:shop_cart/screens/add_to_cart/common_cart_for_all_screen.dart';
import 'package:shop_cart/screens/review_ratings_screen/review_ratings_screen.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/cart_bloc.dart';
import 'package:shop_cart/blocs/chat_bloc.dart';
import 'package:shop_cart/models/cart_item.dart';
import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/chat/chat_detail_screen.dart';
import '../../models/category_product_response.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final String? singleCatId;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.singleCatId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int cartCount = 0;
  bool isInCart = false;
  bool similarProductsFetched = false;
  String? _authToken;
  String? selectedColor;
  String? selectedSize;
  int selectedImageIndex = 0;
  PageController? _pageController;
  int quantity = 1;
  String? selectedVariationId;

  @override
  void initState() {
    super.initState();
    context.read<SingleCategoryBloc>().add(ResetSingleCategory());
    context.read<SingleCategoryBloc>().add(
      FetchSingleCategoryData(singleCatId: widget.singleCatId!),
    );
    _pageController = PageController(initialPage: selectedImageIndex);
  }

  Future<void> _onRefresh() async {
    context.read<SingleCategoryBloc>().add(
      FetchSingleCategoryData(singleCatId: widget.singleCatId!),
    );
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
    context.read<SingleCategoryBloc>().add(ToggleFavoriteEvent(product.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
          CommonCartForAllScreen(),
        ],
      ),
      body: BlocListener<SingleCategoryBloc, SingleCategoryState>(
        listenWhen: (previous, current) => current is SingleCategoryLoaded && previous is! SingleCategoryLoaded, // run only once when loaded
        listener: (context, state) {
          if (state is SingleCategoryLoaded) {
            context.read<SingleCategoryBloc>().add(
              FetchSimilarCategoryProductsData(
                page: 1,
                limit: 10,
                categoryId: state.singleCategoryResponse.data!.categoryId,
                vendorId: state.singleCategoryResponse.data!.vendor.id,
              ),
            );
          }
        },
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<SingleCategoryBloc, SingleCategoryState>(
                  builder: (context, state) {
                    if (state is SingleCategoryLoading) {
                      return LoadingIndicator(height: 500);
                    }
                    else if (state is SingleCategoryError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Error: ${state.message}'),
                          ],
                        ),
                      );
                    }
                    else if (state is SingleCategoryLoaded) {
                      final singleCategoryData = state.singleCategoryResponse.data!;
                      final similarProducts = state.similarProducts;
                      // Filter only color attributes
                      List<String> colors = singleCategoryData.productVeriations
                          .expand((variation) => variation.productVeriationAttributes)
                          .where((attr) {
                        // If value looks like a hex color, consider it a color
                        return attr.value.startsWith("#");
                      })
                          .map((attr) => attr.value)
                          .toSet()
                          .toList();

                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 350,
                                    child: PageView.builder(
                                      controller: _pageController,
                                      itemCount: selectedColor != null
                                          ? singleCategoryData.productVeriations
                                          .firstWhere(
                                              (v) => v.productVeriationAttributes
                                              .any((attr) => attr.value == selectedColor),
                                          orElse: () => singleCategoryData.productVeriations[0])
                                          .images
                                          .length
                                          : singleCategoryData.images.length,
                                      itemBuilder: (context, index) {
                                        String imageUrl;
                                        if (selectedColor != null) {
                                          // show the variation image for selected color
                                          var variation = singleCategoryData.productVeriations.firstWhere(
                                                  (v) => v.productVeriationAttributes
                                                  .any((attr) => attr.value == selectedColor),
                                              orElse: () => singleCategoryData.productVeriations[0]);
                                          imageUrl = variation.images[index];
                                        } else {
                                          // default product image
                                          imageUrl = singleCategoryData.images[index];
                                        }
                                        return Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        );
                                      },
                                    ),
                                  ),
                                  Material(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            singleCategoryData.name,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          PricePattern(
                                            priceText: singleCategoryData.price.toString(),
                                            oldPriceText: widget.product['oldPrice']?.toString(),
                                            discountText: singleCategoryData.discountedPrice.toInt().toString(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (colors.isNotEmpty) ...[
                                    SizedBox(height: 10),
                                    // Colors
                                    Material(
                                      elevation: 0.5,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 5),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 6),
                                                Text('Colors', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
                                                SizedBox(height: 10),
                                                Wrap(
                                                  spacing: 8,
                                                  children: colors.map((colorValue) {
                                                    bool isSelected = selectedColor == colorValue;
                                                    return GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          selectedColor = colorValue;
                                                          var variation = singleCategoryData.productVeriations.firstWhere(
                                                                  (v) => v.productVeriationAttributes
                                                                  .any((attr) => attr.value == selectedColor),
                                                              orElse: () => singleCategoryData.productVeriations[0]);
                                                          selectedImageIndex = 0;
                                                          _pageController?.jumpToPage(selectedImageIndex);
                                                        });
                                                      },
                                                      child: Container(
                                                        width: 30,
                                                        height: 30,
                                                        decoration: BoxDecoration(
                                                          color: Color(int.parse("0xff${colorValue.substring(1)}")),
                                                          shape: BoxShape.circle,
                                                          border: Border.all(
                                                            color: isSelected ? Colors.blue : Colors.white, // selected vs non-selected
                                                            width: 2,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                                SizedBox(height: 8),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (selectedColor != null) ...[
                                    SizedBox(height: 10),
                                    //Sizes
                                    Material(
                                      elevation: 0.5,
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 14, right: 14),
                                        child: Row(
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const SizedBox(height: 8),
                                                Text('Select Size', style: TextStyle(fontWeight: FontWeight.bold)),
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 8,
                                                  children: singleCategoryData.productVeriations
                                                      .where((variation) =>
                                                      variation.productVeriationAttributes
                                                          .any((attr) => attr.value == selectedColor))
                                                      .expand((variation) => variation.productVeriationAttributes
                                                      .where((attr) => !attr.value.startsWith("#"))) // only size
                                                      .map((attr) => attr.value) // get just the size values
                                                      .toSet() // remove duplicates
                                                      .map((sizeValue) {
                                                    bool isSelected = selectedSize == sizeValue;
                                                    return OutlinedButton(
                                                      style: OutlinedButton.styleFrom(
                                                        backgroundColor: isSelected ? Colors.black : Colors.white, // selected vs non-selected
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                                      ),
                                                      onPressed: () {
                                                        print("Selected Size: $sizeValue");
                                                        setState(() {
                                                          selectedSize = sizeValue;
                                                        });
                                                      },
                                                      child: Text(
                                                        sizeValue,
                                                        style: TextStyle(
                                                          color: isSelected ? Colors.white : Colors.black, // text color change if needed
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  // Description
                                  SizedBox(
                                    width: double.infinity,
                                    child: Material(
                                      elevation: 0.5,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Text(singleCategoryData.description),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Shipping Information
                                  Material(
                                    elevation: 0.5,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 8),
                                            const Text(
                                              'Shipping Information',
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(singleCategoryData.shippingMethod),
                                            const SizedBox(height: 16),
                                            // Seller Info
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => VendorProfileScreen(
                                                      storeId: singleCategoryData.vendor.store.first.id,
                                                      profileType: ProfileType.vendor,
                                                      isCurrentUser: true,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Seller Info',
                                                    style: TextStyle(fontWeight: FontWeight.bold),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "${singleCategoryData.vendor.firstName} ${singleCategoryData.vendor.lastName}",
                                                    style: const TextStyle(color: Colors.green),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${singleCategoryData.vendorRating.average} out of 5 | ${singleCategoryData.vendorRating.count} Ratings',
                                                    style: const TextStyle(color: Colors.grey),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Product Ratings & Reviews
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => RatingsReviewsScreen(
                                            productId: singleCategoryData.id,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Material(
                                      elevation: 0.5,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 8),
                                            const Text(
                                              'Product Ratings & Reviews',
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Text(
                                                  singleCategoryData.rating.average.toInt().toString(),
                                                  style: const TextStyle(
                                                    fontSize: 32,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Flexible(
                                                  fit: FlexFit.loose,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      _buildRatingBar(5, singleCategoryData.rating.starBreakdown.five, singleCategoryData.rating.count),
                                                      _buildRatingBar(4, singleCategoryData.rating.starBreakdown.four, singleCategoryData.rating.count),
                                                      _buildRatingBar(3, singleCategoryData.rating.starBreakdown.three, singleCategoryData.rating.count),
                                                      _buildRatingBar(2, singleCategoryData.rating.starBreakdown.two, singleCategoryData.rating.count),
                                                      _buildRatingBar(1, singleCategoryData.rating.starBreakdown.one, singleCategoryData.rating.count),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${singleCategoryData.rating.average} Ratings and ${singleCategoryData.rating.count} Reviews',
                                              style: const TextStyle(color: Colors.grey),
                                            ),
                                            const SizedBox(height: 8),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Similar Items
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: const Text(
                                      'Similar Items',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                            if (similarProducts.isEmpty)
                              LoadingIndicator(height: 24, width: 24, strokeWidth: 2)
                            else
                              SizedBox(
                                height: 240,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: similarProducts.length,
                                  itemBuilder: (context, index) {
                                    final product = similarProducts[index];
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ProductDetailScreen(singleCatId: product.id, product: {}),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 160,
                                        margin: const EdgeInsets.only(right: 12, left: 12),
                                        color: Colors.transparent,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Stack(
                                              children: [
                                                ClipRRect(
                                                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                                                  child: Image.network(
                                                    product.images.first,
                                                    height: 180,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 6,
                                                  right: 6,
                                                  child: GestureDetector(
                                                    onTap: () => _toggleFavorite(product),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withOpacity(0.8),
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
                                                  bottom: 10,
                                                  right: 0,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.only(
                                                        topLeft: Radius.circular(5),
                                                        bottomLeft: Radius.circular(5),
                                                      ), // makes corners circular
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.star,
                                                          color: Colors.cyan,
                                                          size: 16,
                                                        ),
                                                        const SizedBox(width: 2),
                                                        Text(
                                                          '${product.rating.average.toInt().toString()} | ${product.rating.count}',
                                                          style: const TextStyle(
                                                            fontSize: 12,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product.name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 14),
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    children: [
                                                      // Text(
                                                      //   '₹${widget.product['oldPrice']}',
                                                      //   style: const TextStyle(
                                                      //     fontSize: 12,
                                                      //     color: Colors.grey,
                                                      //     decoration:
                                                      //     TextDecoration.lineThrough,
                                                      //   ),
                                                      // ),
                                                      // SizedBox(width: 6),
                                                      Text(
                                                        '₹${product.price.toInt().toString()}',
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        '-${product.discountedPrice.toInt().toString()}%',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.black,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: isInCart
                                  ? _buildCartControls(context, singleCategoryData)
                                  : Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                      ),
                                      onPressed: () {
                                        // if (selectedColor == null) {
                                        //   ScaffoldMessenger.of(context).showSnackBar(
                                        //     const SnackBar(content: Text("Please select color")),
                                        //   );
                                        //   return;
                                        // }
                                        // Get selected variation
                                        ProductVariation selectedVariation = singleCategoryData.productVeriations.firstWhere(
                                              (variation) {
                                            final hasColor = variation.productVeriationAttributes
                                                .any((attr) => attr.value == selectedColor);
                                            final hasSize = variation.productVeriationAttributes
                                                .any((attr) => attr.value == selectedSize);
                                            return hasColor && hasSize;
                                          },
                                          orElse: () => singleCategoryData.productVeriations[0],
                                        );
                                        // API + Bloc call
                                        context.read<AddToCartBloc>().add(
                                          AddToCartApiEvent(
                                            productId: singleCategoryData.id,
                                            quantity: quantity,
                                            selectedVariationId: selectedVariation.id,
                                          ),
                                        );
                                        setState(() {
                                          isInCart = true;
                                        });
                                      },
                                      child: const Text(
                                        "Add to Bag",
                                        style: TextStyle(fontSize: 16, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.message,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        _startChat(context);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return const Center(child: Text('Not data found'));
                    }
                  },
                ),
              ),
              SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }

  void _startChat(BuildContext context) {
    final currentUser =
    context.read<AuthBloc>().state is AuthAuthenticated
        ? (context.read<AuthBloc>().state as AuthAuthenticated).user
        : AuthRepository.getDefaultUser();
    // Try to find the vendor by storeName or username; fallback to default
    final vendor = AuthRepository.getDefaultUsers().firstWhere(
          (user) =>
      user.storeName == widget.product['seller'] ||
          user.username == widget.product['seller'],
      orElse: () => AuthRepository.getDefaultUser(),
    );

    context.read<ChatBloc>().add(StartChat(currentUser.id, vendor.id));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ChatDetailScreen(
          chat: Chat(
            id: 'CHAT-${DateTime.now().millisecondsSinceEpoch}',
            type: ChatType.customerToVendor,
            vendor: vendor,
            messages: [
              Message(
                id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
                senderId: currentUser.id,
                content: "Interested in your products!",
                timestamp: DateTime.now(),
              ),
            ],
            lastUpdated: DateTime.now(),
          ),
        ),
      ),
    );
  }

  Widget _buildCartControls(BuildContext context, ProductData singleCategoryData) {
    final currentUser = context.read<AuthBloc>().state is AuthAuthenticated
        ? (context.read<AuthBloc>().state as AuthAuthenticated).user
        : AuthRepository.getDefaultUser();
    final cartItem = CartItem(
      name: singleCategoryData.name,
      imageUrl: singleCategoryData.images.first,
      price: double.parse(singleCategoryData.price.toString().replaceAll(' zł', '')),
      oldPrice: singleCategoryData.discountedPrice != ''
          ? double.tryParse(singleCategoryData.discountedPrice.toString().replaceAll(' zł', ''))
          : null,
      discount: singleCategoryData.discountedPrice.toString(),
      seller: singleCategoryData.vendor.storeName,
      color: selectedColor ?? "",
      size: selectedSize ?? "",
      quantity: quantity,
    );

    return Row(
      children: [
        // Quantity Selector
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: () {
                  if (quantity > 1) {
                    setState(() => quantity--);
                    context.read<CartCubit>().updateQuantity(
                      cartItem,
                      quantity,
                    );
                  }
                },
              ),
              Text('$quantity', style: const TextStyle(fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () {
                  setState(() => quantity++);
                  context.read<CartCubit>().updateQuantity(
                    cartItem,
                    quantity,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Go to Bag Button
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddToCartScreen()),
              );
            },
            child: const Text(
              "Go To Bag",
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Chat Icon
        Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.message, color: Colors.white),
            onPressed: () {
              _startChat(context);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar(int stars, int count, int totalReviews) {
    double progress = totalReviews > 0 ? count / totalReviews : 0.0;
    return Row(
      children: [
        Text('$stars ★'),
        const SizedBox(width: 8),
        Flexible(
          fit: FlexFit.loose,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: _getStarColor(stars),
          ),
        ),
        const SizedBox(width: 8),
        Text('$count'),
      ],
    );
  }

  Color _getStarColor(int stars) {
    switch (stars) {
      case 5:
        return Colors.green;
      case 4:
        return Colors.blue;
      case 3:
        return Colors.yellow;
      case 2:
        return Colors.orange;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showAddToBagSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Row
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      "assets/images/women.jpeg",
                      height: 70,
                      width: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Rock the Trend in a Stylish Forest Green men's Shirt",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: Icon(Icons.close),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          "100 ",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(),
              const SizedBox(height: 16),
              // Color Selector
              RichText(
                text: TextSpan(
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  children: [
                    TextSpan(
                      text: "Colors: ",
                      style: TextStyle(color: Colors.black54),
                    ),
                    TextSpan(
                      text: "Green",
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  "assets/images/women.jpeg",
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              // Size Selector
              RichText(
                text: TextSpan(
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  children: [
                    TextSpan(
                      text: "Sizes: ",
                      style: TextStyle(color: Colors.black54),
                    ),
                    TextSpan(text: "40", style: TextStyle(color: Colors.black)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    "40",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Add to Bag Button
              // isInCart
              //     ? _buildCartControls(context, ProductData singleCategoryData)
              //     : Row(
              //       children: [
              //         Expanded(
              //           child: ElevatedButton(
              //             style: ElevatedButton.styleFrom(
              //               backgroundColor: Colors.black,
              //               padding: const EdgeInsets.symmetric(vertical: 14),
              //               shape: RoundedRectangleBorder(
              //                 borderRadius: BorderRadius.circular(30),
              //               ),
              //             ),
              //             onPressed: () {
              //               context.read<CartCubit>().addItem(
              //                 CartItem(
              //                   name: widget.product['name'],
              //                   imageUrl: widget.product['imageUrl'],
              //                   price: double.parse(
              //                     widget.product['price'].toString().replaceAll(
              //                       ' zł',
              //                       '',
              //                     ),
              //                   ),
              //                   oldPrice:
              //                       widget.product['oldPrice'] != ''
              //                           ? double.tryParse(
              //                             widget.product['oldPrice']
              //                                 .toString()
              //                                 .replaceAll(' zł', ''),
              //                           )
              //                           : null,
              //                   discount: widget.product['discount'],
              //                   seller:
              //                       widget.product['seller'] ??
              //                       "Unknown Seller",
              //                   color: widget.product['color'] ?? "",
              //                   size: widget.product['size'] ?? "",
              //                   quantity: 1,
              //                 ),
              //               );
              //               setState(() {
              //                 isInCart = true;
              //                 cartCount = 1;
              //               });
              //             },
              //             child: const Text(
              //               "Add to Bag",
              //               style: TextStyle(fontSize: 16, color: Colors.white),
              //             ),
              //           ),
              //         ),
              //         const SizedBox(width: 8),
              //         Container(
              //           decoration: const BoxDecoration(
              //             color: Colors.black,
              //             shape: BoxShape.circle,
              //           ),
              //           child: IconButton(
              //             icon: const Icon(Icons.message, color: Colors.white),
              //             onPressed: () {
              //               _startChat(context);
              //             },
              //           ),
              //         ),
              //       ],
              //     ),
            ],
          ),
        );
      },
    );
  }
}
