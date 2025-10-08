import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/models/seller.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';

/// Full-screen Vendors list, mirroring CustomDrawer's _buildVendorsList
class FollowingListScreen extends StatelessWidget {
  const FollowingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeRepo = RepositoryProvider.of<HomeRepository>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Following (10)'),
      ),
      body: FutureBuilder<List<Seller>>(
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
            padding: const EdgeInsets.only(left: 14, right: 14, top: 10),
            itemCount: sellers.length,
            itemBuilder: (context, index) {
              final seller = sellers[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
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
                  final storeUser = User(
                    id: seller.id,
                    role: UserRole.vendor,
                    storeName: seller.storeName,
                    username: seller.username,
                    storeProfile: seller.imageUrl.isNotEmpty ? seller.imageUrl : 'assets/images/seller.png',
                    storeCoverImage: seller.storeCoverImage.isNotEmpty
                        ? seller.storeCoverImage
                        : 'assets/images/star_cover.jpeg',
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VendorProfileScreen(
                          key: ValueKey('vendor_${seller.id}'),
                          storeId: seller.id,
                          user: storeUser,
                          profileType: ProfileType.store,
                          isCurrentUser: false,
                        ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
