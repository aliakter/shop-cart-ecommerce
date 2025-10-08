// role_toggle_service.dart
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';

class RoleToggleService {
  final AuthRepository authRepository;

  RoleToggleService({required this.authRepository});

  Future<void> toggleRole() async {
    final currentUser = await authRepository.loadCurrentUser();
    final newRole = currentUser.role == UserRole.customer 
      ? UserRole.vendor 
      : UserRole.customer;
    
    await authRepository.updateUser(currentUser.id, {
      'role': newRole.toString().split('.').last,
    });
  }

  Future<void> setCustomerRole() async {
    final currentUser = await authRepository.loadCurrentUser();
    await authRepository.updateUser(currentUser.id, {
      'role': UserRole.customer.toString().split('.').last,
    });
  }

  Future<UserRole> getCurrentRole() async {
    final currentUser = await authRepository.loadCurrentUser();
    return currentUser.role!;
  }
}