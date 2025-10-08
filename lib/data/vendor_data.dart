// data/vendor_data.dart
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/models/vendor_profile.dart';

class VendorData {
  static List<Vendor> getVendors() {
    // This is a placeholder. In a real app, fetch from AuthBloc or a repository
    // Example: Assume a method to get all users from AuthBloc or API
    // For now, we'll simulate with a static list or context-dependent logic
    // Replace with actual data source
    final authState = /* context.read<AuthBloc>().state */ null; // Replace with actual AuthBloc state
    final users = <User>[]; // Replace with actual user list from AuthBloc or repository
    if (authState is AuthAuthenticated) {
      users.add(authState.user); // Add current user as an example
      // Add more users from a repository if available
    }

    return users
        .where((user) => user.role == UserRole.vendor && user.status == 'live')
        .map((user) => Vendor.fromJson(user.toJson())) // user.toJson() returns Map<String, dynamic>
        .toList();

  }
}