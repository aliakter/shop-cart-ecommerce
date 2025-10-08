import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_bloc.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_event.dart';
import 'package:shop_cart/components/show_login_bottom_sheet.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/activity_screen.dart';
import 'package:shop_cart/screens/contact_us_screen.dart';
import 'package:shop_cart/screens/create_order/create_order_screen.dart';
import 'package:shop_cart/screens/faq_list_screen.dart';
import 'package:shop_cart/screens/followers_following/followers_list_screen.dart';
import 'package:shop_cart/screens/inventory/inventory_screen.dart';
import 'package:shop_cart/screens/language_screen.dart';
import 'package:shop_cart/screens/my_sales/my_sales_screen.dart';
import 'package:shop_cart/screens/orders/orders_screen.dart';
import 'package:shop_cart/screens/quick_default/quick_default_screen.dart';
import 'package:shop_cart/screens/return_request/return_request_list_screen.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';
import 'package:shop_cart/repositories/vendor_repository.dart';
import '../l10n/app_localizations.dart';
import 'address/choose_address_selection_screen.dart';
import 'package:shop_cart/screens/audio_language_full_screen.dart';
import 'package:shop_cart/screens/followers_following/following_list_screen.dart';

class ProfileView extends StatefulWidget {
  final User? user;
  
  const ProfileView({super.key, this.user});

  @override
  ProfileViewState createState() => ProfileViewState();
}

class ProfileViewState extends State<ProfileView> {
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user ?? AuthRepository.getDefaultUser();
  }

  String get _professionalName {
    final state = context.read<AuthBloc>().state;
    final u = state is AuthAuthenticated ? state.user : _user;

    print("rrrrrrrrrrrrrrr: ${u.role}");
    // Guest হলে শুধু "Guest User"
    if (u.role == UserRole.guest) {
      return 'Guest User';
    }

    // Vendor হলে প্রথমে storeName দেখাবে
    final isVendor = u.role == UserRole.vendor || u.role == UserRole.vendorPending;
    if (isVendor) {
      final store = (u.storeName ?? '').trim();
      if (store.isNotEmpty) return store;
    }

    // Customer/Vendor এর জন্য নাম থাকলে প্রথম নাম + শেষ নাম দেখাবে
    final first = (u.firstName ?? '').trim();
    final last = (u.lastName ?? '').trim();
    if (first.isNotEmpty || last.isNotEmpty) {

      print("666666666666666666: $first $last");
      return [first, last].where((p) => p.isNotEmpty).join(' ');
    }

    // Username fallback (যদি থাকে)
    final uname = (u.username ?? '').trim();
    if (uname.isNotEmpty) {
      return uname.startsWith('@') ? uname : '@$uname';
    }

    // একদম কিছুই না থাকলে fallback
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
 final authState = context.read<AuthBloc>().state;
    final u = authState is AuthAuthenticated ? authState.user : _user;
  // Static seller visuals per drawer header request
 String staticProfileAsset = (authState is AuthAuthenticated && authState.user.role == UserRole.vendor)
      ? 'assets/images/bag_logo.webp'
      : 'assets/images/women.jpg';
    const String staticCoverAsset = 'assets/images/banner image.jpg';

    final List<_ProfileOption> options = [
      _ProfileOption(
        icon: Icons.receipt_long_outlined,
        title: localizations.orders,
        subtitle: localizations.viewTrackOrders,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()),
      ),),
      _ProfileOption(
        icon: Icons.sell_outlined,
        title: localizations.mySales,
        subtitle: localizations.trackYourOnlineSales,
         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MySalesScreen())),
      ),
      _ProfileOption(
        icon: Icons.inventory_2_outlined,
        title: localizations.inventory,
        subtitle: localizations.manageYourProducts,
         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen())),
      ),
      _ProfileOption(
        icon: Icons.refresh_rounded,
        title: "Return Request",
        subtitle: "Return Request",
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReturnRequestListScreen())),
      ),
      _ProfileOption(
        icon: Icons.shopping_bag_rounded,
        title: "Create Order",
        subtitle: "Create Order",
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen())),
      ),
      _ProfileOption(
        icon: Icons.location_on_outlined,
        title: localizations.savedAddresses,
        subtitle: localizations.manageYourProducts,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChooseAddressSelectionScreen())),
      ),
      _ProfileOption(
        icon: Icons.home_work_outlined,
        title: localizations.warehouseAddress,
        subtitle: localizations.manageYourWarehouseAddresses,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChooseAddressSelectionScreen())),
      ),
      _ProfileOption(
        icon: Icons.production_quantity_limits,
        title: "Quick Default",
        subtitle: "quick default",
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuickDefaultScreen())),
      ),
      _ProfileOption(
        icon: Icons.timeline_outlined,
        title: localizations.activity,
        subtitle: localizations.trackAllYourSocialCircleActivity,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityScreen()),
      ),),
      _ProfileOption(
        icon: Icons.group_add_outlined,
        title: localizations.referFriends,
        subtitle: localizations.earnRewards,
        onTap: () {},
      ),
      // _ProfileOption(
      //   icon: Icons.language_outlined,
      //   title: localizations.changeLanguage,
      //   subtitle: localizations.selectLanguage,
      //   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen())),
      // ),
      _ProfileOption(
        icon: Icons.help_outline,
        title: localizations.faqs,
        subtitle: localizations.frequentlyAskedQuestions,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FAQListScreen())),
      ),
      _ProfileOption(
        icon: Icons.contact_mail_outlined,
        title: localizations.contactUs,
        subtitle: localizations.hereToHelpAnytime,
        onTap: () {
           Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ContactUsScreen()),
    );
        },
      ),
      _ProfileOption(
        icon: Icons.info_outline,
        title: localizations.aboutUs,
        subtitle: localizations.learnMoreAboutUs,
        onTap: () {},
      ),
      _ProfileOption(
        icon: Icons.logout,
        title: localizations.signOut,
        subtitle: localizations.logOutOfYourAccount,
        onTap: () {
          _showSignOutBottomSheet(context);
        },
      ),
    ];

    List<_ProfileOption> visibleOptions = options.where((opt) {
      if (authState is AuthAuthenticated && (authState.user.role == UserRole.customer || authState.user.role == UserRole.guest)) {
        return opt.title != localizations.mySales &&
               opt.title != localizations.inventory &&
               opt.title != localizations.warehouseAddress &&
               opt.title != "Return Request" &&
               opt.title != "Create Order";
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        toolbarHeight: 120,
        leadingWidth: 285,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: GestureDetector(
            onTap: () {
              // Navigate to own profile (moved from chevron action)
              final state = context.read<AuthBloc>().state;
              final user = state is AuthAuthenticated ? state.user : AuthRepository.getDefaultUser();
              if(user.role==UserRole.guest){
              showLoginBottomSheet(context);
                   return;
              }
              final isVendor = user.role == UserRole.vendor || user.role == UserRole.vendorPending;
              final profileType = isVendor ? ProfileType.store : ProfileType.customer;

              // Build user payload with static visuals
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
                  builder: (ctx) => RepositoryProvider.value(
                    value: RepositoryProvider.of<VendorProfileRepository>(context),
                    child: BlocProvider(
                      create: (innerCtx) => VendorProfileBloc(
                        vendorRepository: RepositoryProvider.of<VendorProfileRepository>(innerCtx),
                        storeId: user.id,
                      )..add(FetchVendorProfile(storeId: user.id)),
                      child: VendorProfileScreen(
                        key: ValueKey('vendor_${user.id}'),
                        storeId: user.id,
                        user: navUser,
                        profileType: profileType,
                        isCurrentUser: true,
                      ),
                    ),
                  ),
                ),
              ).then((updatedUser) {
                if (updatedUser != null) {
                  setState(() {
                    _user = updatedUser;
                  });
                }
              });
            },
            child: Row(
              children: [
                Builder(
                  builder: (_) {
                    return CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey[300],
                      backgroundImage:
                      (_user.role != UserRole.guest &&
                          _user.profileImage != null &&
                          _user.profileImage!.isNotEmpty)
                          ? NetworkImage(_user.profileImage!)
                          : null,
                      child: (_user.role == UserRole.guest ||
                          _user.profileImage == null ||
                          _user.profileImage!.isEmpty)
                          ? const Icon(Icons.person, color: Colors.white, size: 30)
                          : null,
                    );
                  },
                ),
                SizedBox(width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    Text(
                      _professionalName,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    // Follow / Following button placed in actions to prevent overflow
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 170,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if(u.role == UserRole.vendor)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Center(child: Text('10', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white))),
                                SizedBox(
                                  height: 30,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      side: const BorderSide(color: Colors.white70),
                                      foregroundColor: Colors.white,
                                      visualDensity: VisualDensity.compact,
                                      minimumSize: const Size(0, 26),
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => const FollowersListScreen()),
                                      );
                                    },
                                    child: const Text('Followers', style: TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                ),
                              ],
                            ),
                          if(u.role == UserRole.vendor)
                            SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Center(child: Text('25', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white))),
                              SizedBox(
                                height: 30,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    side: const BorderSide(color: Colors.white70),
                                    foregroundColor: Colors.white,
                                    visualDensity: VisualDensity.compact,
                                    minimumSize: const Size(0, 26),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const FollowingListScreen()),
                                    );
                                  },
                                  child: Text('Following', style: TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0, top: 8.0),
            child: Column(
              children: [

              IconButton(
                  icon: Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),

              ],
            ),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: Colors.grey[900],
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AudioLanguageFullScreen(),
                        ),
                      );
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
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: 16),
        children: [
          // Quick preferences moved to AppBar bottom so they don't scroll
          ...visibleOptions.map((opt) {
            return Column(
              children: [
                ListTile(
                  leading: Icon(opt.icon, color: Colors.blueGrey[300]),
                  title: Text(opt.title,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  subtitle: Text(opt.subtitle,
                      style: TextStyle(color: Colors.blueGrey[300], fontSize: 14)),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                 onTap: opt.onTap,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Divider(height: 1, thickness: 1, color: Colors.grey),
                ),
              ],
            );
          }).toList(),
          SizedBox(height: 25),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 100.0),
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 15),
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.black,
                child: const Text(
                  '!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                "Are you sure you want to Sign Out?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context); // close sheet
                      },
                      child: const Text(
                        "No",
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () async {
                        await signOut(context); // আগে logout করবে
                        Navigator.pop(context); // তারপর bottomsheet বন্ধ করবে
                      },
                      child: const Text(
                        "Ok",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 4,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> signOut(BuildContext context) async {
    try {
      await RepositoryProvider.of<AuthRepository>(context).clearAuth();
      // Sign out হয়ে গেলে redirect করো
      Navigator.pop(context);
    } catch (e) {
      print("Sign out error: $e");
    }
  }
}

class _ProfileOption {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}