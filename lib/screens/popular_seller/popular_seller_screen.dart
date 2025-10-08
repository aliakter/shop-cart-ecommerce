import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/popular_seller/popular_seller_bloc.dart';
import 'package:shop_cart/models/seller.dart';
import 'package:shop_cart/models/user.dart'; // Import User and UserRole
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';

import '../../blocs/popular_seller/popular_seller_event.dart';
import '../../blocs/popular_seller/popular_seller_state.dart'; // Import VendorProfileScreen

class PopularSellersScreen extends StatefulWidget {
  final List<Seller> sellers;

  const PopularSellersScreen({super.key, required this.sellers});

  @override
  State<PopularSellersScreen> createState() => _PopularSellersScreenState();
}

class _PopularSellersScreenState extends State<PopularSellersScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _limit = 10;

  @override
  void initState() {
    super.initState();
    context.read<PopularSellerBloc>().add(ResetPopularSeller());
    context.read<PopularSellerBloc>().add(FetchPopularSellerData(page: 1, limit: _limit));
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<PopularSellerBloc>().state;
        if (state is PopularSellerLoaded && state.hasMore) {
          final nextPage = state.page + 1;
          context.read<PopularSellerBloc>().add(FetchPopularSellerData(page: nextPage, limit: _limit));
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    context.read<PopularSellerBloc>().add(FetchPopularSellerData(page: 1, limit: _limit, refresh: true));
    // wait until loaded or error (simple approach)
    await context.read<PopularSellerBloc>().stream.firstWhere((s) => s is! PopularSellerLoading);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Popular Sellers'),
        leading: BackButton(color: Colors.black87),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Seller',
                filled: true,
                fillColor: Colors.grey[200],
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search),
                contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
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
          BlocBuilder<PopularSellerBloc, PopularSellerState>(
            builder: (context, state) {
              if (state is PopularSellerLoading) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is PopularSellerError) {
                return Expanded(
                  child: Center(
                    child: Text(state.message),
                  ),
                );
              } else if (state is PopularSellerLoaded) {
                final popularSeller = state.popularSellerStore;
                if (popularSeller.isEmpty) {
                  return const Expanded(
                    child: Center(child: Text('No Popular Seller')),
                  );
                }
                return Expanded(
                  child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: GridView.count(
                      crossAxisCount: 2,
                      padding: const EdgeInsets.all(14),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.65,
                      children: popularSeller.map((seller) {
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            onTap: () {
                              final storeUser = User(
                                id: seller.id,
                                role: UserRole.vendor,
                                storeName: seller.storeName,
                                username: seller.userName,
                                storeProfile: seller.profileImage,
                                storeCoverImage: seller.coverImage,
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundImage: NetworkImage(seller.profileImage),
                                ),
                                const SizedBox(height: 8),
                                Text(seller.storeName,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text("@${seller.userName}",
                                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    minimumSize: const Size(90, 30),
                                  ),
                                  child: const Text("Follow"),
                                )
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }
              return const Expanded(child: SizedBox()); // fallback
            },
          ),
        ],
      ),
    );
  }
}