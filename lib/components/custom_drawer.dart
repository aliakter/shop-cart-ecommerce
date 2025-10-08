import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_bloc.dart';
import 'package:shop_cart/data/category_data.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/models/seller.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/category_products/category_product_screen.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';
import 'package:shop_cart/repositories/vendor_repository.dart';
import 'package:shop_cart/screens/audio_language_full_screen.dart';

import '../blocs/vendor/vendor_profile_event.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}
class _CustomDrawerState extends State<CustomDrawer> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          User currentUser;

          if (state is AuthAuthenticated) {
            currentUser = state.user;
          } else {

            currentUser = AuthRepository.getDefaultUser();
          }

          return Column(
            children: [
              _buildHeader(currentUser),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCategoriesList(),
                    _buildVendorsList(), // ✅ pass user
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(User? user) {
    // Static seller visuals per request
     String staticProfileAsset =user!.role ==UserRole.vendor ?'assets/images/bag_logo.webp' :'assets/images/women.jpg';
    const String staticCoverAsset = 'assets/images/';

    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey[300],
                backgroundImage:  AssetImage(staticProfileAsset),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${user.firstName ?? ''} ${user.lastName ?? ''}',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                 
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                        final isVendor = user.role == UserRole.vendor || user.role == UserRole.vendorPending;
                        final profileType = isVendor ? ProfileType.store : ProfileType.customer;

                        // Prepare user payload depending on profile type
                        final navUser = isVendor
                            ? User(
                                id: user.id,
                                role: UserRole.vendor,
                                storeName: user.storeName ?? 'Opolium',
                                username: user.username ?? '@opolium',
                                storeProfile: staticProfileAsset,
                                storeCoverImage: staticCoverAsset,
                              )
                            : User(
                                id: user.id,
                                role: UserRole.customer,
                                username: user.username ?? '@username',
                                firstName: user.firstName ?? 'Richard Julius',
                                lastName: user.lastName,
                                profileImage: user.profileImage ?? 'assets/images/women.jpg',
                              );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => BlocProvider(
                              create: (innerCtx) => VendorProfileBloc(
                                vendorRepository: RepositoryProvider.of<VendorProfileRepository>(innerCtx),
                                storeId: user.id,
                              )..add(FetchVendorProducts()),
                              child: VendorProfileScreen(
                                key: ValueKey('vendor_${user.id}'),
                                storeId: user.id,
                                user: navUser,
                                profileType: profileType,
                                isCurrentUser: true,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Quick preferences below profile
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AudioLanguageFullScreen(),
                      ),
                    );
                    // No explicit result since full screen shows inline UI.
                    // If dialog inside returns via Navigator.pop, Home handles session flags.
                  },
                  icon: const Icon(Icons.headset, color: Colors.white),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text('Audio language'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/app-language');
                  },
                  icon: const Icon(Icons.translate, color: Colors.white),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  label: const Text('App language'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.black12,
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.black,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.black54,
        tabs: const [
          Tab(text: 'Categories'),
          Tab(text: 'Stores'),
        ],
      ),
    );
  }

  Widget _buildCategoriesList() {
    final categories = CategoryData.getCategories();

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final displayName = category.id == '1' ? "Women's Fashion" : category.name;
        return ListTile(
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: Colors.grey[200],
            backgroundImage: category.imageUrl != null ? AssetImage(category.imageUrl!) : null,
          ),
          title: Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryProductsScreen(categoryName: displayName, categoryId: "",),
              ),
            );
          },
        );
      },
    );
  }

  /// ✅ Now vendors list comes from `User`
  /// 
  Widget _buildVendorsList() {
    final homeRepo = RepositoryProvider.of<HomeRepository>(context);
  // read auth state when needed inside navigation

    return FutureBuilder<List<Seller>>(
      future: homeRepo.fetchPopularSellers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No sellers available'));
        }

        final sellers = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: sellers.length,
          itemBuilder: (context, index) {
            final seller = sellers[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              leading: CircleAvatar(
                radius: 26,
                backgroundImage: AssetImage(seller.imageUrl),
                child: (seller.imageUrl.isEmpty) ? const Icon(Icons.store, color: Colors.white) : null,
              ),
              title: Text(seller.storeName ?? 'Store', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(seller.username, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Flexible(child: Text(seller.location ?? 'Unknown', style: const TextStyle(fontSize: 12, color: Colors.grey))),
                    ],
                  ),
                ],
              ),
              trailing: Text('${seller.sellerRating ?? 0.0} ★', style: const TextStyle(color: Colors.grey)),
              onTap: () {
                Navigator.pop(context);
                final storeUser = User(
                  id: seller.id,
                  role: UserRole.vendor,
                  storeName: seller.storeName,
                  username: seller.username,
                  // Use asset avatar if available to keep UI consistent
                  storeProfile: seller.imageUrl.isNotEmpty ? seller.imageUrl : 'assets/images/seller.png',
          storeCoverImage: seller.storeCoverImage.isNotEmpty
            ? seller.storeCoverImage
                      : 'assets/images/star_cover.jpeg',
                );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider(
                        create: (ctx) => VendorProfileBloc(
                          vendorRepository: RepositoryProvider.of<VendorProfileRepository>(ctx),
                          storeId: seller.id,
                        )..add(FetchVendorProducts()),
                        child: VendorProfileScreen(
                          key: ValueKey('vendor_${seller.id}'),
                          storeId: seller.id,
                          user: storeUser,
                          // When navigating from drawer we want to show store details
                          profileType: ProfileType.store,
                          isCurrentUser: false,
                        ),
                      ),
                    ),
                  );
              },
            );
          },
        );
      },
    );
  }


}
