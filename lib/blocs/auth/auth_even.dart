// import 'package:shop_cart/models/user.dart';

// abstract class AuthEvent {}

// class CheckAuthStatus extends AuthEvent {}

// class UpdateUserRole extends AuthEvent {
//   final UserRole newRole;

//   UpdateUserRole(this.newRole);
// }
import 'package:shop_cart/models/user.dart';

abstract class AuthEvent {}

// Initial authentication check
class CheckAuthStatus extends AuthEvent {}

// Update user role and information
class UpdateUserRole extends AuthEvent {
  final UserRole newRole;
  final Map<String, dynamic>? userData;

  UpdateUserRole(this.newRole, {this.userData});
}

class CheckUserVerification extends AuthEvent {
  final String phoneNumber;
  CheckUserVerification(this.phoneNumber);
}


// Send OTP to phone number
class SendOtp extends AuthEvent {
  final String phoneNumber;

  SendOtp(this.phoneNumber);
}

// Verify OTP
class VerifyOtp extends AuthEvent {
  final String phoneNumber;
  final String otp;
  final Map<String, dynamic>? userData;  // Add this parameter

  VerifyOtp(this.phoneNumber, this.otp, {this.userData});  // Make it optional
}

// Verify guest OTP (different response shape)
class VerifyGuestOtp extends AuthEvent {
  final String phoneNumber;
  final String otp;
  VerifyGuestOtp(this.phoneNumber, this.otp);
}

// Complete vendor profile after approval
class CompleteVendorProfile extends AuthEvent {
  final String profileImage;
  final String coverImage;
  final Map<String, dynamic>? additionalData;

  CompleteVendorProfile({
    required this.profileImage,
    required this.coverImage,
    this.additionalData,
  });
}

// Admin approves vendor
class ApproveVendor extends AuthEvent {
  final String userId;

  ApproveVendor(this.userId);
}

// Add this to your auth_event.dart file
class UpdateVendorDetails extends AuthEvent {
  final String? profilePhoto;
  final String? coverPhoto;
  final Map<String, dynamic>? otherDetails;

  UpdateVendorDetails({
    this.profilePhoto,
    this.coverPhoto,
    this.otherDetails,
  });
}

class FetchBusinessTypes extends AuthEvent {}