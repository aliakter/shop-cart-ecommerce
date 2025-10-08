import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/home/home_state.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/screens/categories/categories_screen.dart';
import 'package:shop_cart/screens/category_products/category_product_screen.dart';
import 'package:shop_cart/screens/popular_seller/popular_seller_screen.dart';
import 'package:shop_cart/screens/single_category/product_detail_screen.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';
import '../../blocs/home/home_bloc.dart';
import '../../blocs/home/home_event.dart';
import '../../utils/image.dart';
import '../../utils/color.dart';
import 'package:shop_cart/data/runtime_prefs.dart';
import 'package:shop_cart/components/audience_preference_dialog.dart';
import 'package:shop_cart/screens/live/audience_live_screen.dart';
import 'package:shop_cart/screens/live/live_shows_all_screen.dart';
import 'package:shop_cart/screens/live/audience_replay_screen.dart';
import 'package:shop_cart/screens/live/audience_upcoming_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _maybeShowAudiencePref(BuildContext context) async {
    // Only once per app run, and only if nothing selected yet
  if (RuntimePrefs.audPrefShownThisSession || RuntimePrefs.audioLanguages.isNotEmpty || RuntimePrefs.audPrefDialogOpen) return;
    if (!context.mounted) return;
  RuntimePrefs.audPrefDialogOpen = true;
  final result = await showDialog<List<String>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AudiencePreferenceDialog(
        initialSelected: RuntimePrefs.audioLanguages.toList(),
      ),
    );
    if (result != null && result.isNotEmpty) {
      RuntimePrefs.audioLanguages = result.toSet();
      RuntimePrefs.audPrefShownThisSession = true;
    }
  RuntimePrefs.audPrefDialogOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    // Trigger audience preference prompt after first frame so home stays visible behind.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowAudiencePref(context));
    return 
    BlocProvider(
      create: (context) => HomeBloc(repository: RepositoryProvider.of<HomeRepository>(context))..add(FetchHomeData()),
      child: Builder(
        builder: (context) {
          return BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state.isLoading) {
                return Center(child: CircularProgressIndicator());
              }
              if (state.error != null) {
                return Center(child: Text('Error: ${state.error}'));
              }

              return 
              Container(
                color: Colors.white,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SizedBox(
                          height: 45,
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search for items, brands ...',
                              prefixIcon: Icon(Icons.search, color: ColorUtils.textColor),
                              filled: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Streaming Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CategoriesScreen(),
                                    ),
                                  );
                                  },
                                child: Text('View all', style: TextStyle(color: ColorUtils.accentColor))),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: state.categories.map((category) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(30),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LiveShowsAllScreen(
                                      streams: state.ongoingStreams,
                                      categories: state.categories,
                                      replays: state.replays,
                                      upcoming: state.upcoming,
                                      initialCategory: category.name,
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  ImageUtils.getCategoryImage(category.imageUrl ?? ''),
                                  SizedBox(height: 5),
                                  Text(category.name, style: TextStyle(color: ColorUtils.textColor)),
                                ],
                              ),
                            ),
                          )).toList(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Live Streaming', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                                onPressed: () {
                                  // Navigate to All Live Shows screen
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LiveShowsAllScreen(
                                        streams: state.ongoingStreams,
                                        categories: state.categories,
                                        replays: state.replays,
                                        upcoming: state.upcoming,
                                        // initialCategory: 'All', // Keep All by default here
                                      ),
                                    ),
                                  );
                                },
                                child: Text('View all', style: TextStyle(color: ColorUtils.accentColor))),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: state.ongoingStreams.map((stream) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: _LiveStreamCard(
                                imageName: stream.imageUrl,
                                title: stream.title,
                                viewers: stream.viewers,
                                onTap: () {
                                  // Open audience live viewer with full-screen playback and product cards
                                  final products = state.topDeals.isNotEmpty
                                      ? state.topDeals.take(4).toList()
                                      : state.newArrivals.take(4).toList();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AudienceLiveScreen(
                                        
                                        streamID: stream.streamID,
                                        storeName: stream.title,
                                        viewers: stream.viewers,
                                        products: products,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      SizedBox(height: 8,),
                      SizedBox(
  height: 100,
  width: double.infinity,
  child: Image.asset(
    'assets/images/banner image.jpg',
    fit: BoxFit.cover, // or BoxFit.fill / BoxFit.fitWidth
  ),
),
                      // Replay section
                      SizedBox(height: 8,),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Replay', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LiveShowsAllScreen(
                                      streams: state.ongoingStreams,
                                      categories: state.categories,
                                      replays: state.replays,
                                      upcoming: state.upcoming,
                                      initialSubTab: 'Replay',
                                    ),
                                  ),
                                );
                              },
                              child: Text('View all', style: TextStyle(color: ColorUtils.accentColor)),
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: state.replays.map((replay) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: GestureDetector(
                                onTap: () {
                                  final products = state.topDeals.isNotEmpty
                                      ? state.topDeals.take(4).toList()
                                      : state.newArrivals.take(4).toList();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AudienceReplayScreen(
                                        title: replay.title,
                                        imageUrl: replay.imageUrl,
                                        storeName: replay.title,
                                        products: products,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 130,
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            radius: 12,
                                            backgroundImage: AssetImage('assets/images/cloth_logo.webp'),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              replay.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: ImageUtils.getStreamImage(
                                            replay.imageUrl,
                                            width: 150,
                                            height: 220,
                                          ),
                                        ),
                                        // REPLAY badge top-left
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: ColorUtils.replayBadgeColor,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'REPLAY',
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                        ),
                                        // Center play icon
                                        const Positioned.fill(
                                          child: Center(
                                            child: CircleAvatar(
                                              radius: 22,
                                              backgroundColor: Colors.white,
                                              child: Icon(Icons.play_arrow, color: Colors.black),
                                            ),
                                          ),
                                        ),
                                        // Duration bottom-left (if available)
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          child: Text(
                                            replay.duration,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      //  Top Deals section
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Top Deals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                                onPressed: () {
                                  // Navigate to category screen with all deals
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CategoryProductsScreen(categoryName: 'Top Deals', categoryId: "",),
                                    ),
                                  );
                                },
                                child: Text('View all', style: TextStyle(color: ColorUtils.accentColor))
                            ) ],
                        ),
                      ),
                      SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  child: Row(
    children: state.topDeals.map((deal) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: deal.toMap(), singleCatId: '',),
            ),
          );
        },
        child: Container(
          width: 150,
          margin: const EdgeInsets.only(right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with discount badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      deal.imageUrl,
                      width: 150,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                        Container(
                          width: 150,
                          height: 150,
                          color: Colors.grey[200],
                          child: Icon(Icons.image_not_supported),
                        ),
                    ),
                  ),
                  Positioned(
                    top: 5,
                    left: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColorUtils.dealBadgeColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${deal.discount}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              // Product details
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deal.name,  // Changed from deal.title to deal.name
                      style: const TextStyle(
                        color: ColorUtils.textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const SizedBox(height: 4),
                    // Unified price pattern
                    PricePattern(
                      priceText: deal.price,
                      oldPriceText: deal.oldPrice,
                      discountText: deal.discount,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList(),
  ),
), //upcoming section
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Upcoming', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LiveShowsAllScreen(
                                      streams: state.ongoingStreams,
                                      categories: state.categories,
                                      replays: state.replays,
                                      upcoming: state.upcoming,
                                      initialSubTab: 'Upcoming',
                                    ),
                                  ),
                                );
                              },
                              child: Text('View all', style: TextStyle(color: ColorUtils.accentColor)),
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: state.upcoming.map((up) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AudienceUpcomingScreen(
                                        title: up.title,
                                        imageUrl: up.imageUrl,
                                        scheduledLabel: up.scheduledTime,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 130,
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            radius: 12,
                                            backgroundImage: AssetImage('assets/images/cloth_logo.webp'),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              up.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: ImageUtils.getDealImage(
                                            up.imageUrl,
                                            width: 150,
                                            height: 220,
                                          ),
                                        ),
                                        // UPCOMING badge top-left
                                        Positioned(
                                          top: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.blue,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'UPCOMING',
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                        ),
                                        // Time tag bottom-left
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.55),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.schedule, size: 14, color: Colors.white),
                                                const SizedBox(width: 4),
                                                Text(
                                                  up.scheduledTime,
                                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      // New Arrivals Section (added after Upcoming)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('New Arrivals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorUtils.textColor)),
                            TextButton(
                                onPressed: () {
                                  // Navigate to category screen with all deals
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CategoryProductsScreen(categoryName: 'New Arrival', categoryId: "",),
                                    ),
                                  );
                                },
                                child: Text('View all', style: TextStyle(color: ColorUtils.accentColor))),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: state.newArrivals.take(6).map((deal) {
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(product: deal.toMap(), singleCatId: '',),
                                  ),
                                );
                              },
                              child: Container(
                                width: 140,
                                margin: const EdgeInsets.only(right: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
                                        deal.imageUrl,
                                        width: 140,
                                        height: 110,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      deal.name,
                                      style: const TextStyle(
                                        color: ColorUtils.textColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 4),
                                    PricePattern(
                                      priceText: deal.price,
                                      oldPriceText: deal.oldPrice,
                                      discountText: deal.discount,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      // Popular Sellers Section
                      Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Popular Sellers',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PopularSellersScreen(sellers: state.popularSellers),
                              ),
                            );
                          },
                          child: Text('View all', style: TextStyle(color: ColorUtils.accentColor))
                        ),
                      ],
                    ),
                  ),
                      Container(
  // Outer Container - Add styling here if needed (e.g., margin, padding, color)
  margin: EdgeInsets.symmetric(vertical: 8.0), // Optional: Adds some vertical spacing
  child: Container(
    height: 222,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: state.popularSellers.length,
      itemBuilder: (context, index) {
        final seller = state.popularSellers[index];
        return Card(
           color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.only(left: 12.0,right: 12,top: 6),
            child: InkWell(
              onTap: () {
                final storeUser = User(
                  id: seller.id,
                  role: UserRole.vendor,
                  storeName: seller.storeName,
                  username: seller.username,
                  storeProfile: seller.imageUrl,
                  storeCoverImage: seller.storeCoverImage,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VendorProfileScreen(
                      storeId: seller.id,
                      user: storeUser,
                      profileType: ProfileType.store,
                      isCurrentUser: false,
                    ),
                  ),
                );
              },
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: AssetImage(seller.imageUrl),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(seller.storeName!, style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(seller.username, style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(
                          child: Icon(Icons.star, color: Colors.yellow, size: 18),
                          alignment: PlaceholderAlignment.middle,
                        ),
                        TextSpan(
                          text: ' ${seller.sellerRating ?? 0.0}',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                     Row(
                       children: [
                        Icon(Icons.location_on,size: 14,),
                       SizedBox(width: 5,),
                         Text(
                          seller.location ?? 'Unknown', // Dynamic location
                                            style: TextStyle(fontSize: 12, color: Colors.grey),
                                           textAlign: TextAlign.center,
                                          ),
                       ],
                     ),
                 // SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // TODO: Toggle follow status
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: seller.isFollowing ? Colors.grey : Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: Size(100, 30),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(seller.isFollowing ? 'Following' : 'Follow'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  ),
),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LiveStreamCard extends StatelessWidget {
  final String imageName;
  final String title;
  final int viewers;
  final VoidCallback onTap;
  const _LiveStreamCard({
    super.key,
    required this.imageName,
    required this.title,
    required this.viewers,
    required this.onTap,
  });

  String _formatViewers(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
             SizedBox(
            width: 130,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 12,
                  backgroundImage: AssetImage('assets/images/cloth_logo.webp'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ImageUtils.getStreamImage(
                  imageName,
                  width: 150,
                  height: 220,
                ),
              ),
              // LIVE badge
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
              // viewers pill
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.remove_red_eye, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        _formatViewers(viewers),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
         
        ],
      ),
    );
  }
}

// AudiencePreferenceDialog moved to components/audience_preference_dialog.dart