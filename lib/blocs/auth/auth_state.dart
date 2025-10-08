// import 'package:shop_cart/models/user.dart';

// abstract class AuthState {}

// class AuthInitial extends AuthState {}

// class AuthLoading extends AuthState {}

// class AuthAuthenticated extends AuthState {
//   final User user;

//   AuthAuthenticated({required this.user});
// }

// class AuthError extends AuthState {
//   final String message;

//   AuthError({required this.message});
// }

import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/models/user.dart';

import '../../models/business_type_response.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;

  AuthAuthenticated({required this.user});
}

class OtpSent extends AuthState {
  final String phoneNumber;
  final String verificationId;

  OtpSent(this.phoneNumber, this.verificationId);
}

class OtpVerified extends AuthState {}

class VendorPendingApproval extends AuthState {
  final User user;

  VendorPendingApproval({required this.user});
}

class VendorApproved extends AuthState {
  final User user;

  VendorApproved({required this.user});
}

class ProfileCompleted extends AuthState {
  final User user;

  ProfileCompleted({required this.user});
}

class AuthError extends AuthState {
  final String message;

  AuthError({required this.message});
}

class BusinessTypeLoaded extends AuthState {
  final List<BusinessType> types;

  BusinessTypeLoaded({required this.types});

  @override
  List<Object?> get props => [types];
}

class BusinessTypeError extends AuthState {
  final String message;

  BusinessTypeError({required this.message});

  @override
  List<Object?> get props => [message];
}