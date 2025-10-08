import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_bloc.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_state.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/edit_user_profile.dart';
import 'package:shop_cart/screens/single_category/product_detail_screen.dart';
import 'package:shop_cart/screens/store_setup_screen.dart';
import 'package:shop_cart/screens/vendor_profile/rating_builder.dart';
import 'package:shop_cart/screens/vendor_profile/store_review_rating.dart';
import '../../blocs/vendor/vendor_profile_event.dart';
import '../../models/vendor_profile.dart';

enum ProfileType { customer, vendor, store }

class VendorProfileScreen extends StatefulWidget {
  final String storeId;
  final User? user;
  final ProfileType profileType;
  final bool? isCurrentUser;

  const VendorProfileScreen({
    super.key,
    required this.storeId,
    this.user,
    this.profileType = ProfileType.vendor,
    this.isCurrentUser = true,
  });

  @override
  VendorProfileScreenState createState() => VendorProfileScreenState();
}

class VendorProfileScreenState extends State<VendorProfileScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late TabController _subTabController;
  int _selectedTabIndex = 0;
  int _selectedSubTabIndex = 0;
  String? _authToken;
  String? _profileImagePath;
  User? _user;
  bool _isOwnProfile = false;
  String sortBy = '';
  bool _hasFetchedReviews = false;

  @override
  void initState() {
    super.initState();
    context.read<VendorProfileBloc>().add(FetchVendorProfile(storeId: widget.storeId));
    _user = widget.user ?? AuthRepository.getDefaultUser();
    _tabController = TabController(length: 4, vsync: this);
    _subTabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {_handleTabChange();});
    _subTabController.addListener(() {
      setState(() => _selectedSubTabIndex = _subTabController.index);
    });
    _profileImagePath = widget.profileType == ProfileType.store ? _user!.storeProfile : _user!.profileImage;
  }

  Future<void> _onRefresh() async {
    context.read<VendorProfileBloc>().add(
      FetchVendorProfile(storeId: widget.storeId),
    );
    // wait until loaded or error (simple approach)
    await context.read<VendorProfileBloc>().stream.firstWhere(
          (s) => s is! VendorProfileLoading,
    );
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;
    if (_tabController.index == 3 && !_hasFetchedReviews) {
      context.read<VendorProfileBloc>().add(
        FetchVendorReviewRatingData(
          storeId: widget.storeId,
          page: 1,
          refresh: true,
          starFilter: '',
          sortBy: sortBy,
        ),
      );
      _hasFetchedReviews = true;
    }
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
    context.read<VendorProfileBloc>().add(
      ToggleFavoriteEvent(product.id, widget.storeId),
    );
  }

  void _toggleFollow(String storeId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please login first to add to follow"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    context.read<VendorProfileBloc>().add(ToggleFollowEvent(storeId));
  }

  // --------- Helpers / Getters ---------
  String? get _displayCoverImage => widget.profileType != ProfileType.store
          ? 'assets/images/banner cover.jpeg'
          : _user?.storeCoverImage;

  String? get _displayProfileImage {
    if (widget.profileType == ProfileType.store) {
      return _user?.storeProfile ?? 'assets/images/default.png';
    } else {
      return _user?.profileImage ?? 'assets/images/default.png';
    }
  }

  String get _displayName =>
      widget.profileType == ProfileType.store
          ? _user?.storeName ?? 'Store Name'
          : '${_user?.firstName ?? ''} ${_user?.lastName ?? ''}'.trim();

  String get _displayUsername =>
      widget.profileType == ProfileType.store
          ? '@${_user?.storeName?.replaceAll(' ', '').toLowerCase() ?? 'store'}'
          : _user?.username ?? '@username';

  String _getInitials(String? firstName, String? lastName, String? email) {
    if ((firstName ?? '').isNotEmpty || (lastName ?? '').isNotEmpty) {
      return '${(firstName ?? '').isNotEmpty ? firstName![0] : ''}'
              '${(lastName ?? '').isNotEmpty ? lastName![0] : ''}'.toUpperCase();
    } else if ((email ?? '').length >= 2) {
      return email!.substring(0, 2).toUpperCase();
    }
    return 'US';
  }

  ImageProvider _getImageProvider(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      return AssetImage(imagePath);
    } else if (imagePath.startsWith('http')) {
      return NetworkImage(imagePath);
    } else if (imagePath.startsWith('file://')) {
      return FileImage(File(imagePath.substring(7)));
    } else if (imagePath.startsWith('/')) {
      return FileImage(File(imagePath));
    }
    return AssetImage('assets/images/men.jpg');
  }

  ImageProvider? _getProfileImage() {
    if (_profileImagePath == null || _profileImagePath!.isEmpty) return null;
    return _getImageProvider(_profileImagePath!);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _subTabController.dispose();
    super.dispose();
  }

  // --------- UI ---------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (authState is AuthError) {
            return Center(child: Text(authState.message));
          }
          final user = (authState is AuthAuthenticated) ? authState.user : null;
          _isOwnProfile = user != null && user.id == widget.storeId;
          return BlocBuilder<VendorProfileBloc, VendorProfileState>(
            builder: (context, state) {
              if (state is VendorProfileLoadings) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is VendorProfileLoaded) {
                double? averageRating = state.averageRating;
                int? totalReviews = state.totalReviews;
                List<Product> products = state.products;
                final vendorProfileInfo = state.vendorProfileResponse?.data;
                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ================= HEADER (fixed height; no overflow) =================
                        SizedBox(
                          height: 260,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Cover
                              Positioned(
                                child: Container(
                                  height: 210,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                    image: DecorationImage(
                                      image:
                                          vendorProfileInfo!.coverImage != null
                                              ? _getImageProvider(
                                                vendorProfileInfo.coverImage!,
                                              )
                                              : widget.profileType ==
                                                  ProfileType.store
                                              ? AssetImage(
                                                'assets/images/default.png',
                                              )
                                              : const AssetImage(
                                                    'assets/images/star_cover.jpeg',
                                                  )
                                                  as ImageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              // Top icons
                              Positioned(
                                top: 40,
                                left: 16,
                                right: 16,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildTopIcon(
                                      Icons.arrow_back,
                                      () => Navigator.pop(context),
                                    ),
                                    Row(
                                      children: [
                                        _buildTopIcon(Icons.share, () {}),
                                        const SizedBox(width: 12),
                                        if ((widget.isCurrentUser == true &&
                                                widget.profileType ==
                                                    ProfileType.vendor) ||
                                            (widget.profileType ==
                                                    ProfileType.store &&
                                                widget.isCurrentUser ==
                                                    true)) ...[
                                          _buildTopIcon(Icons.store, () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (_) => StoreSetupScreen(
                                                      user: _user!,
                                                    ),
                                              ),
                                            ).then((updatedUser) {
                                              if (updatedUser != null)
                                                setState(
                                                  () => _user = updatedUser,
                                                );
                                            });
                                          }),
                                        ],

                                        if ((widget.isCurrentUser == true &&
                                                widget.profileType ==
                                                    ProfileType.vendor) ||
                                            (widget.profileType ==
                                                    ProfileType.store &&
                                                widget.isCurrentUser == true) ||
                                            (widget.profileType ==
                                                    ProfileType.customer &&
                                                widget.isCurrentUser ==
                                                    true)) ...[
                                          const SizedBox(width: 12),

                                          _buildTopIcon(Icons.settings, () {
                                            // settings tap
                                          }),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Avatar + Edit button
                              Positioned(
                                left: 16,
                                bottom: 0,
                                child: SizedBox(
                                  width: 110,
                                  height: 110,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned.fill(
                                        child: CircleAvatar(
                                          backgroundColor: Colors.grey[200],
                                          foregroundImage:
                                              vendorProfileInfo.profileImage !=
                                                          null &&
                                                      vendorProfileInfo
                                                          .profileImage!
                                                          .isNotEmpty
                                                  ? _getImageProvider(
                                                    vendorProfileInfo
                                                        .profileImage!,
                                                  )
                                                  : null,
                                          child:
                                              _displayProfileImage == null ||
                                                      _displayProfileImage!
                                                          .isEmpty
                                                  ? Text(
                                                    widget.profileType ==
                                                            ProfileType.store
                                                        ? _user?.storeName
                                                                ?.substring(0, 2)
                                                                .toUpperCase() ??
                                                            'ST'
                                                        : _getInitials(
                                                          _user?.firstName,
                                                          _user?.lastName,
                                                          _user?.email,
                                                        ),
                                                    style: TextStyle(
                                                      fontSize: 24,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.grey[800],
                                                    ),
                                                  )
                                                  : null,
                                        ),
                                      ),
                                      if (widget.isCurrentUser == true &&
                                          (widget.profileType ==
                                                  ProfileType.vendor ||
                                              widget.profileType ==
                                                  ProfileType.store ||
                                              widget.profileType ==
                                                  ProfileType.customer))
                                        Positioned(
                                          right: -2,
                                          bottom: -2,
                                          child: Material(
                                            color: Colors.blue,
                                            shape: const CircleBorder(),
                                            elevation: 2,
                                            child: InkWell(
                                              customBorder: const CircleBorder(),
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder:
                                                        (_) =>
                                                            EditUserProfileScreen(
                                                              user: _user!,
                                                              profileType:
                                                                  widget
                                                                      .profileType,
                                                            ),
                                                  ),
                                                ).then((updatedUser) {
                                                  if (updatedUser != null)
                                                    setState(
                                                      () => _user = updatedUser,
                                                    );
                                                });
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.all(6),
                                                child: Icon(
                                                  Icons.edit,
                                                  size: 18,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // ================= END HEADER =================

                        // Header info
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${vendorProfileInfo.storeName}",
                                style: const TextStyle(color: Colors.black),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${vendorProfileInfo.vendor!.firstName} ${vendorProfileInfo.vendor!.lastName}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if ((widget.isCurrentUser == true &&
                                      widget.profileType == ProfileType.vendor) ||
                                  (widget.isCurrentUser == false &&
                                      widget.profileType == ProfileType.vendor) ||
                                  (widget.profileType == ProfileType.store &&
                                      widget.isCurrentUser == true) ||
                                  (widget.isCurrentUser == false &&
                                      widget.profileType == ProfileType.store) ||
                                  (widget.profileType == ProfileType.customer &&
                                      widget.isCurrentUser != true)) ...[
                                const SizedBox(height: 6),
                                RatingBuilder(
                                  rating: vendorProfileInfo.averageRating ?? 0,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _buildStatsColumn('0', 'Shows'),
                                    const SizedBox(width: 16),
                                    _buildStatsColumn(
                                      "${vendorProfileInfo.followersCount}",
                                      'Followers',
                                    ),
                                    const SizedBox(width: 16),
                                    _buildStatsColumn('0', 'Following'),
                                  ],
                                ),
                              ] else ...[
                                const SizedBox(height: 8),
                                _buildStatsColumn('0', 'Following'),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Action buttons
                        if (user!.id == widget.storeId)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildActionButton(Icons.show_chart, 'Activity'),
                                _buildActionButton(Icons.shopping_bag, 'My Sales'),
                              ],
                            ),
                          ),
                        const SizedBox(height: 4),
                        // Follow Button (hidden for own profile)
                        if (!_isOwnProfile)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: BlocBuilder<VendorProfileBloc, VendorProfileState>(
                                builder: (context, state) {
                                  if (state is VendorProfileLoaded) {
                                    return OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(color: Colors.black, width: 1.5),
                                        backgroundColor: Colors.white,
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                      ),
                                      onPressed: state.isFollowLoading
                                          ? null
                                          : () => _toggleFollow(vendorProfileInfo.id.toString()),
                                      child: state.isFollowLoading
                                          ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                              : Text(
                                                state.vendorProfileResponse!.data!.isFollowing == true
                                                    ? "Unfollow"
                                                    : "Follow",
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                    );
                                  }
                                  return Container();
                                },
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        if ((widget.profileType == ProfileType.customer && widget.isCurrentUser != true) ||
                            (widget.profileType == ProfileType.vendor) ||
                            (widget.profileType == ProfileType.store)) ...[
                          // Tabs
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black12,
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: TabBar(
                              controller: _tabController,
                              indicatorColor: Colors.black,
                              labelColor: Colors.black,
                              unselectedLabelColor: Colors.grey,
                              tabs: [
                                Tab(text: _isOwnProfile == false ? 'Products' : 'Inventory'),
                                Tab(text: 'Shows'),
                                Tab(text: 'Reels'),
                                Tab(text: 'Reviews'),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 420,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                Builder(
                                  builder: (context) {
                                    if (vendorProfileInfo.products.isNotEmpty) {
                                      return GridView.builder(
                                        padding: EdgeInsets.all(8),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 8,
                                              mainAxisSpacing: 8,
                                              childAspectRatio: 0.7,
                                            ),
                                        itemCount:
                                            vendorProfileInfo.products.length,
                                        itemBuilder: (context, index) {
                                          final product =
                                              vendorProfileInfo.products[index];
                                          return GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (_) => ProductDetailScreen(
                                                        singleCatId: product.id,
                                                        product: {},
                                                      ), // Assuming ProductDetailScreen can handle Map
                                                ),
                                              );
                                            },
                                            child: Column(
                                              children: [
                                                Expanded(
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                          Radius.circular(12),
                                                        ),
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
                                                            onTap:
                                                                () =>
                                                                    _toggleFavorite(
                                                                      product,
                                                                    ),
                                                            child: Container(
                                                              decoration:
                                                                  BoxDecoration(
                                                                    color: Colors
                                                                        .white
                                                                        .withOpacity(
                                                                          0.9,
                                                                        ),
                                                                    shape:
                                                                        BoxShape
                                                                            .circle,
                                                                  ),
                                                              padding:
                                                                  const EdgeInsets.all(
                                                                    6,
                                                                  ),
                                                              child: Icon(
                                                                product.isFav
                                                                    ? Icons
                                                                        .favorite
                                                                    : Icons
                                                                        .favorite_border,
                                                                color:
                                                                    product.isFav
                                                                        ? Colors
                                                                            .red
                                                                        : Colors
                                                                            .black,
                                                                size: 22,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Positioned(
                                                          bottom: 10,
                                                          right: 0,
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal: 4,
                                                                  vertical: 2,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: Colors.white,
                                                              borderRadius:
                                                                  BorderRadius.only(
                                                                    topLeft:
                                                                        Radius.circular(
                                                                          5,
                                                                        ),
                                                                    bottomLeft:
                                                                        Radius.circular(
                                                                          5,
                                                                        ),
                                                                  ),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.star,
                                                                  color:
                                                                      Colors.cyan,
                                                                  size: 16,
                                                                ),
                                                                const SizedBox(
                                                                  width: 2,
                                                                ),
                                                                Text(
                                                                  '${product.rating} | ${product.ratingCount}',
                                                                  style: const TextStyle(
                                                                    fontSize: 12,
                                                                    color:
                                                                        Colors
                                                                            .grey,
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
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        product.name,
                                                        maxLines: 1,
                                                        overflow:
                                                            TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            '₹${product.price}',
                                                            style: const TextStyle(
                                                              fontSize: 12,
                                                              color: Colors.grey,
                                                              decoration:
                                                                  TextDecoration
                                                                      .lineThrough,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 6,
                                                          ),
                                                          Text(
                                                            '₹${product.price}',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color:
                                                                      Colors.red,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            width: 4,
                                                          ),
                                                          Text(
                                                            '-${product.discountedPrice}%',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 12,
                                                                  color:
                                                                      Colors
                                                                          .black,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      );
                                    }
                                    return Container();
                                  },
                                ),
                                // Shows (with sub-tabs)
                                Column(
                                  children: [
                                    TabBar(
                                      controller: _subTabController,
                                      indicatorColor: Colors.black,
                                      labelColor: Colors.black,
                                      unselectedLabelColor: Colors.grey,
                                      tabs: const [
                                        Tab(text: 'Live'),
                                        Tab(text: 'Upcoming'),
                                        Tab(text: 'Replay'),
                                      ],
                                    ),
                                    Expanded(
                                      child: TabBarView(
                                        controller: _subTabController,
                                        children: const [
                                          Center(
                                            child: Text(
                                              'Live shows content goes here',
                                            ),
                                          ),
                                          Center(
                                            child: Text(
                                              'Upcoming shows content goes here',
                                            ),
                                          ),
                                          Center(
                                            child: Text(
                                              'Replay shows content goes here',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                // Reels
                                const Center(
                                  child: Text('Reels content goes here'),
                                ),
                                // Reviews
                                BlocBuilder<VendorProfileBloc, VendorProfileState>(
                                  builder: (context, state) {
                                    if (state is VendorProfileLoaded) {
                                      if (state.isReviewFiltering) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      final reviews = state.reviewRating;
                                      final averageRating = state.averageRating;
                                      final totalReviews = state.totalReviews;
                                      final starBreakdown = state.starBreakdown;

                                      if (averageRating != null && totalReviews != null && starBreakdown != null) {
                                        return StoreReviewRating(
                                          storeId: widget.storeId,
                                          review: reviews,
                                          averageRating: averageRating,
                                          totalReviews: totalReviews,
                                          starBreakdown: starBreakdown,
                                          isFiltering: state.isFiltering, // 🔹 pass loader
                                        );
                                      }
                                    }
                                    return SizedBox.shrink();
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                );
              } else if (state is VendorProfileErrors) {
                return SizedBox(height: MediaQuery.of(context).size.height / 1, width: double.infinity, child: Center(child: Text("Store Not Found", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),)));
              }
              return const Center(child: CircularProgressIndicator());
            },
          );
        },
      ),
    );
  }

  // --------- Small Builders ---------
  Widget _buildStatsColumn(String value, String label) {
    return Row(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 35),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Icon(icon, color: Colors.black, size: 20),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.black.withOpacity(0.5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
