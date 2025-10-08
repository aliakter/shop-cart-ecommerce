import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_even.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/components/show_login_bottom_sheet.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/add_product/add_product_screen.dart';
import 'package:shop_cart/screens/add_to_cart/common_cart_for_all_screen.dart';
import 'package:shop_cart/screens/auth/email_password_setup_screen.dart';
import 'package:shop_cart/screens/auth/registration_screen.dart';
import 'package:shop_cart/screens/auth/vendor_request_pending_screen.dart';
import 'package:shop_cart/screens/chat/chat_list_screen.dart';
import 'package:shop_cart/screens/favourite/favourite_product_screen.dart';
import 'package:shop_cart/screens/go_live/go_live_screen.dart';
import 'package:shop_cart/screens/dashboard/home_screen.dart';
import 'package:shop_cart/screens/categories/categories_screen.dart';
import 'package:shop_cart/screens/dashboard/reels_screen.dart';
import 'package:shop_cart/screens/create%20_reel/create_reel_screen.dart';
import 'package:shop_cart/screens/payment/payment_screen.dart';
import 'package:shop_cart/screens/payment/qr_code_payment_screen.dart';
import 'package:shop_cart/screens/profile_view.dart';
import 'package:shop_cart/screens/store_setup_screen.dart';
import 'package:shop_cart/screens/wallet/wallet_screen.dart';
import 'package:shop_cart/utils/color.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../blocs/vendor/vendor_profile_bloc.dart';
import '../../blocs/vendor/vendor_profile_event.dart';
import '../../blocs/vendor/vendor_profile_state.dart';

class DashboardScreen extends StatefulWidget {
  final int initialTabIndex;
  const DashboardScreen({this.initialTabIndex = 0, super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  late int _selectedIndex;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? _authToken;
  List<Widget> get _screens => <Widget>[
        HomeScreen(),
        Center(child: Text('Live Streams (Audience View)')),
        ReelsScreen(
          onBack: () {
            setState(() {
              _selectedIndex = 0; // go back to Home to restore bottom bar
            });
          },
        ),
        CategoriesScreen(),
        ChatListScreen(),
      ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex;
  }

  void _onItemTapped(int index) {
    if (index == 4) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        print('user role chating:${authState.user.role}');
      }
      // If user is not authenticated or is a guest, require login/registration first
      if (authState is! AuthAuthenticated || authState.user.role == UserRole.guest) {
        // open login flow (bottom sheet)
        showLoginBottomSheet(context);
        return;
      }
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  // new changes
  // dashboard_screen.dart
  void _showRoleToggleDialog(BuildContext context) {
    final authBloc = BlocProvider.of<AuthBloc>(context);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (dialogContext, state) {
            final currentRole = state is AuthAuthenticated ? state.user.role : UserRole.customer;

            return AlertDialog(
              title: Text('Developer Tools'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Current Role: ${currentRole.toString().split('.').last}'),
                  SizedBox(height: 20),
                  Wrap(spacing: 8, children: [
                    ElevatedButton(
                      onPressed: () {
                        authBloc.add(UpdateUserRole(UserRole.guest));
                        Navigator.pop(dialogContext);
                      },
                      child: Text('Set Guest'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        authBloc.add(UpdateUserRole(UserRole.customer));
                        Navigator.pop(dialogContext);
                      },
                      child: Text('Set Customer'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        authBloc.add(UpdateUserRole(UserRole.vendor));
                        Navigator.pop(dialogContext);
                      },
                      child: Text('Set Vendor'),
                    ),
                  ]),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VendorProfileBloc, VendorProfileState>(
      listener: (context, state) {
        if (state is VendorStatusLoaded) {
          final status = state.status;
          final user = (context.read<AuthBloc>().state as AuthAuthenticated).user;

          print("ddddddd:ddddd:dddd:ddd:dd:d: $status");
          if (status == 'Approved') {
            _showVendorAddOptions(context);
          } else if (status == 'Document Approved') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EmailPasswordSetupScreen()),
            );
          } else if (status == 'Document Submitted') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StoreSetupScreen(user: user)),
            );
          } else if (status == 'Form Approved') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StoreSetupScreen(user: user)),
            );
          } else if (status == 'PENDING') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => VendorRequestPendingScreen()),
            );
          }
        } else if (state is VendorStatusError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isVendor = state is AuthAuthenticated && state.user.role == UserRole.vendor;
          return Scaffold(
            backgroundColor: Colors.white,
            key: _scaffoldKey,
            // Open ProfileView as a drawer while keeping its UI/logic the same
            drawer: Drawer(
              width: MediaQuery.of(context).size.width * 0.8,
              child: ProfileView(),
            ),
            appBar: _selectedIndex == 2 || _selectedIndex == 3 || _selectedIndex == 4
                ? null
                : AppBar(
              backgroundColor: Colors.white,
              title: Text('ShopCart', style: TextStyle(fontSize: 24, color: ColorUtils.textColor)),
              leading: IconButton(
                icon: Icon(Icons.menu),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              actions: [
                IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () {
                      final currentState = context.read<AuthBloc>().state;
                      if (currentState is AuthAuthenticated) {
                        final user = currentState.user;
                        if (user.role == UserRole.guest || user.role == UserRole.customer) {
                          // _showVendorAddOptions(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => RegistrationScreen(user: user)),
                          );
                        } else if (user.role == UserRole.vendor) {
                          context.read<VendorProfileBloc>().add(FetchVendorStatus());
                        }
                      }
                    }
                ),
                IconButton(
                  icon: const Icon(
                      LucideIcons.wallet,
                      size: 20, color: Colors.black
                  ),
                  onPressed: () {
                    // wallet action
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => PaymentScreen()),
                    // );
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => WalletScreen()),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.favorite_border_rounded),
                  onPressed: () async {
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FavouriteProductScreen()),
                    );
                  },
                ),
                CommonCartForAllScreen(),
                IconButton(
                  icon: Icon(Icons.developer_mode),
                  onPressed: () {
                    _showRoleToggleDialog(context);
                  },
                ),
              ],
            ),
            body: _screens[_selectedIndex],
            floatingActionButton: isVendor && _selectedIndex == 0
                ? Transform.translate(
              offset: Offset(0, 10),
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => GoLiveScreen()));
                },
                backgroundColor: Colors.black,
                label: Text('Go Live', style: TextStyle(color: Colors.white)),
                icon: Icon(Icons.videocam, color: Colors.white),
                shape: StadiumBorder(),
              ),
            )
                : null,
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
            bottomNavigationBar: _selectedIndex == 2
                ? null
                : BottomAppBar(
              color: Colors.white,
              shape: CircularNotchedRectangle(),
              notchMargin: 8.0,
              child: SizedBox(
                height: 65,
                child: Row(
                  children: [
                    Expanded(child: _buildNavItem(icon: Icons.home, label: 'Home', index: 0)),
                    Expanded(child: _buildNavItem(icon: Icons.live_tv, label: 'Live', index: 1)),
                    Expanded(child: _buildNavItem(icon: Icons.video_library, label: 'Reels', index: 2)),
                    Expanded(child: _buildNavItem(icon: Icons.category, label: 'Category', index: 3)),
                    Expanded(child: _buildNavItem(icon: Icons.chat, label: 'Chat', index: 4)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.black : Colors.grey),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.grey,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVendorAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create New', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            _buildAddOptionButton(
              context,
              icon: Icons.post_add,
              label: 'Create a Reel',
              onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateReelScreen(),
                    ),
                  );
              },
            ),
            SizedBox(height: 15),
            _buildAddOptionButton(
              context,
              icon: Icons.add_shopping_cart,
              label: 'Add a Product',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(
                      showImagePickerImmediately: true,
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildAddOptionButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.black, size: 24),
            SizedBox(width: 15),
            Text(label, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }
}