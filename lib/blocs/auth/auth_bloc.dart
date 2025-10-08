import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_even.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<UpdateUserRole>(_onUpdateUserRole);
    on<SendOtp>(_onSendOtp);
    on<VerifyOtp>(_onVerifyOtp);
    on<VerifyGuestOtp>(_onVerifyGuestOtp);
    on<CompleteVendorProfile>(_onCompleteVendorProfile);
    on<ApproveVendor>(_onApproveVendor);
    on<UpdateVendorDetails>(_onUpdateVendorDetails);
    on<FetchBusinessTypes>((event, emit) async {
      emit(AuthLoading());
      try {
        final response = await authRepository.fetchBusinessType();
        emit(BusinessTypeLoaded(
          types: response.data,
        ));
      } catch (e) {
        emit(BusinessTypeError(message: e.toString()));
      }
    });
  }

  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
  final user = await authRepository.loadCurrentUser();
      emit(AuthAuthenticated(user: user));
    } catch (e) {
      emit(AuthError(message: 'Failed to initialize user: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyGuestOtp(VerifyGuestOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final ok = await authRepository.verifyGuestOtp(
        phoneNumber: event.phoneNumber,
        otp: event.otp,
      );
      if (!ok) throw Exception('Guest OTP verify failed');

      // Load current user and promote to vendor
      var user = await authRepository.loadCurrentUser();
      // If backend returns token only, we still flip role client-side as per UX
      user = await authRepository.updateUser(user.id, {'role': 'vendor'});
      emit(AuthAuthenticated(user: user));
    } catch (e) {
      emit(AuthError(message: 'Failed to verify guest OTP: ${e.toString()}'));
    }
  }

/*  Future<void> _onUpdateUserRole(UpdateUserRole event, Emitter<AuthState> emit) async {
    if (state is AuthAuthenticated) {
      emit(AuthLoading());
      try {
        final currentUser = (state as AuthAuthenticated).user;
        print('Current user role: ${currentUser.role}');
        final updatedUser = await authRepository.updateUser(
          currentUser.id,
          {
            'role': event.newRole.toString().split('.').last,
          },
        );
        emit(AuthAuthenticated(user: updatedUser));
      } catch (e) {
        emit(AuthError(message: 'Failed to update user role: ${e.toString()}'));
      }
    }
  }
*/
  Future<void> _onSendOtp(SendOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      print('is working before SendOtp2');
      final verificationId = await authRepository.sendOtp(event.phoneNumber);
      print('working on otp send in block');
      emit(OtpSent(event.phoneNumber, verificationId));
    } catch (e) {
      emit(AuthError(message: 'Failed to send OTP: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyOtp(VerifyOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await authRepository.verifyOtp(
        phoneNumber: event.phoneNumber,
        otp: event.otp,
        verificationId: '',
        userData: event.userData,
      );
      if (user.role == UserRole.vendorPending) {
        emit(VendorPendingApproval(user: user));
      } else {
        emit(AuthAuthenticated(user: user));
      }
    } catch (e) {
      emit(AuthError(message: 'Failed to verify OTP: ${e.toString()}'));
    }
  }

  Future<void> _onCompleteVendorProfile(CompleteVendorProfile event, Emitter<AuthState> emit) async {
    if (state is AuthAuthenticated) {
      emit(AuthLoading());
      try {
        final currentUser = (state as AuthAuthenticated).user;
        final updatedUser = await authRepository.completeVendorProfile(
          currentUser.id,
          {
            'profileImage': event.profileImage,
            'coverImage': event.coverImage,
            ...?event.additionalData,
          },
        );
        emit(ProfileCompleted(user: updatedUser));
      } catch (e) {
        emit(AuthError(message: 'Failed to complete profile: ${e.toString()}'));
      }
    }
  }

  Future<void> _onApproveVendor(ApproveVendor event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await authRepository.approveVendor(event.userId);
      emit(VendorApproved(user: user));
    } catch (e) {
      emit(AuthError(message: 'Failed to approve vendor: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateVendorDetails(UpdateVendorDetails event, Emitter<AuthState> emit) async {
    if (state is AuthAuthenticated) {
      emit(AuthLoading());
      try {
        final currentUser = (state as AuthAuthenticated).user;
        final updatedUser = await authRepository.updateUser(
          currentUser.id,
          {
            'profilePhoto': event.profilePhoto,
            'coverPhoto': event.coverPhoto,
            ...?event.otherDetails,
          },
        );
        emit(AuthAuthenticated(user: updatedUser));
      } catch (e) {
        emit(AuthError(message: 'Failed to update vendor details: ${e.toString()}'));
      }
    }
  }

  //new changes
Future<void> _onUpdateUserRole(UpdateUserRole event, Emitter<AuthState> emit) async {
  try {
    final currentUser = await authRepository.loadCurrentUser();
    final updatedUser = await authRepository.updateUser(
      currentUser.id,
      {'role': event.newRole.toString().split('.').last},
    );
    
    // Emit the new state immediately
    emit(AuthAuthenticated(user: updatedUser));
  } catch (e) {
    emit(AuthError(message: 'Role update failed: ${e.toString()}'));
  }
}}
