import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_even.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/components/loading_indicator.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/store_setup_screen.dart';
import 'package:shop_cart/screens/auth/vendor_request_pending_screen.dart';

class RegistrationScreen extends StatefulWidget {
  final User? user;
  const RegistrationScreen({super.key, this.user});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _navigated = false;
  bool _promoted = false;
  bool isLoading = false;
  // Personal
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _personalPinCodeController = TextEditingController();
  final _personalCityController = TextEditingController();
  String? _selectedPersonalState;
  final _personalAddressController = TextEditingController();

  // Store
  final _storeNameController = TextEditingController();
  final _storePinCodeController = TextEditingController();
  final _storeCityController = TextEditingController();
  String? _selectedStoreState;
  final _storeBusinessTypeController = TextEditingController();
  final _storeAddressController = TextEditingController();

  // Social
  final _facebookUrlController = TextEditingController();
  final _instagramUrlController = TextEditingController();
  final _youtubeUrlController = TextEditingController();
  String? _selectedBusinessTypeId;
  final List<String> _states = const [
    'Andhra Pradesh','Arunachal Pradesh','Assam','Bihar','Chhattisgarh','Goa','Gujarat','Haryana','Himachal Pradesh','Jharkhand','Karnataka','Kerala','Madhya Pradesh','Maharashtra','Manipur','Meghalaya','Mizoram','Nagaland','Odisha','Punjab','Rajasthan','Sikkim','Tamil Nadu','Telangana','Tripura','Uttar Pradesh','Uttarakhand','West Bengal'
  ];

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    if (u != null) {
      _firstNameController.text = u.firstName ?? '';
      _lastNameController.text = u.lastName ?? '';
      _mobileController.text = u.phone ?? '';
      _emailController.text = u.email ?? '';
      _personalPinCodeController.text = u.pinCode ?? '';
      _personalCityController.text = u.city ?? '';
      _selectedPersonalState = u.state;
      _personalAddressController.text = u.address ?? '';

      _storeNameController.text = u.storeName ?? '';
      _storePinCodeController.text = u.storePinCode ?? '';
      _storeCityController.text = u.storeCity ?? '';
      _selectedStoreState = u.storeState;
      _storeBusinessTypeController.text = '';
      _storeAddressController.text = u.storeAddress ?? '';

      _facebookUrlController.text = u.facebookUrl ?? '';
      _instagramUrlController.text = u.instagramUrl ?? '';
      _youtubeUrlController.text = u.youtubeUrl ?? '';
      if (u.state != null) {
        final match = _states.firstWhere(
              (s) => s.toLowerCase() == u.state!.toLowerCase(),
          orElse: () => '', // return empty string
        );
        _selectedPersonalState = match.isEmpty ? null : match;
      }
    }
    context.read<AuthBloc>().add(FetchBusinessTypes());
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _personalPinCodeController.dispose();
    _personalCityController.dispose();
    _personalAddressController.dispose();

    _storeNameController.dispose();
    _storePinCodeController.dispose();
    _storeCityController.dispose();
    _storeBusinessTypeController.dispose();
    _storeAddressController.dispose();

    _facebookUrlController.dispose();
    _instagramUrlController.dispose();
    _youtubeUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
       
        if (state is OtpSent) {
          _showOtpDialog(context, state.phoneNumber);
        } else if (state is AuthAuthenticated) {
          final role = state.user.role;
          final status = (state.user.status ?? '').toUpperCase();
          print('Auth state changed: ${state.user.status}');
          // If backend still says guest/customer, promote once
          if ((role == UserRole.guest || role == UserRole.customer) && !_promoted) {
            _promoted = true;
            context.read<AuthBloc>().add(UpdateUserRole(UserRole.vendor));
          }
          // APPROVED -> navigate to StoreSetup; PENDING -> show pending screen
          if (status == 'APPROVED') {
            if (_navigated) return;
            _navigated = true;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => StoreSetupScreen(user: state.user),
              ),
            );
          } else if (status == 'PENDING' || status.isEmpty) {
            if (_navigated) return;
            _navigated = true;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const VendorRequestPendingScreen()),
            );
          }
        } else if (state is AuthError) {
       
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Seller Registration', style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPersonalInfoSection(),
                const SizedBox(height: 16),
                _buildStoreInfoSection(),
                const SizedBox(height: 16),
                _buildSocialMediaSection(),
                const SizedBox(height: 20),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    filled: true,
    fillColor: Colors.black12,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    labelStyle: const TextStyle(color: Colors.grey),
    floatingLabelStyle: const TextStyle(color: Colors.grey),
  );

  Widget _buildPersonalInfoSection() {
    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: const [Icon(Icons.person), SizedBox(width: 5), Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: _inputDecoration('First Name'),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: _inputDecoration('Last Name'),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mobileController,
              decoration: _inputDecoration('Mobile Number').copyWith(
                // Put both flag and +91 inside prefixIcon with enough width
                prefixIcon: SizedBox(
                  width: _mobileController.text.isEmpty ? 86 : 56,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/india.png', width: 24, height: 16),
                      if (_mobileController.text.isEmpty) ...[
                        const SizedBox(width: 6),
                        const Text('+91', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                prefixIconConstraints: BoxConstraints(minWidth: _mobileController.text.isEmpty ? 86 : 56, minHeight: 0),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Required';
                }
                if (_mobileController.text.isNotEmpty) {
                  // Input started from scratch → expect 10 digits
                  if (value.length != 10) return 'Invalid mobile number (should be 10 digits)';
                } else {
                  // User already started typing → treat as full number with prefix included in UI
                  if (value.length != 13) return 'Invalid mobile number (should be 13 digits including +91)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: _inputDecoration('Email Address'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Required';
                if (!value!.contains('@')) return 'Invalid email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _personalPinCodeController,
              decoration: _inputDecoration('Pin Code'),
              keyboardType: TextInputType.number,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Flexible(
                  flex: 1,
                  child: TextFormField(
                    controller: _personalCityController,
                    decoration: _inputDecoration('City'),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _selectedPersonalState,
                    decoration: _inputDecoration('State'),
                    items: _states.map((s) => DropdownMenuItem<String>(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setState(() => _selectedPersonalState = v),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: 'India',
              enabled: false,
              decoration: _inputDecoration('Country').copyWith(prefixIcon: const Icon(Icons.location_on)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _personalAddressController,
              decoration: _inputDecoration('Address'),
              maxLines: 2,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreInfoSection() {
    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: const [Icon(Icons.store), SizedBox(width: 5), Text('Store Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _storeNameController,
              decoration: _inputDecoration('Store Name'),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            const Text('Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _storePinCodeController,
              decoration: _inputDecoration('Pin Code'),
              keyboardType: TextInputType.number,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Flexible(
                  flex: 1,
                  child: TextFormField(
                    controller: _storeCityController,
                    decoration: _inputDecoration('City'),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _selectedStoreState,
                    decoration: _inputDecoration('State'),
                    items: _states.map((s) => DropdownMenuItem<String>(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (v) => setState(() => _selectedStoreState = v),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: 'India',
              enabled: false,
              decoration: _inputDecoration('Country').copyWith(prefixIcon: const Icon(Icons.location_on)),
            ),
            const SizedBox(height: 24),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading) {
                  return const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: LoadingIndicator(height: 20, width: 20),
                  );
                } else if (state is BusinessTypeError) {
                  return Text('Error: ${state.message}', style: TextStyle(color: Colors.red));
                } else if (state is BusinessTypeLoaded) {
                  return DropdownButtonFormField<String>(
                    value: _selectedBusinessTypeId,
                    decoration: _inputDecoration('Business Type'),
                    items: state.types.map((bt) => DropdownMenuItem<String>(
                      value: bt.id,
                      child: Text(bt.name),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBusinessTypeId = value;
                        final selected = state.types.firstWhere((t) => t.id == value);
                        _storeBusinessTypeController.text = selected.name;
                      });
                    },
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _storeAddressController,
              decoration: _inputDecoration('Address'),
              maxLines: 2,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialMediaSection() {
    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: const [Icon(Icons.share), SizedBox(width: 5), Text('Social Media Links', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _facebookUrlController,
              decoration: _inputDecoration('Facebook URL').copyWith(prefixIcon: const Icon(Icons.facebook, color: Colors.blue)),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _instagramUrlController,
              decoration: _inputDecoration('Instagram URL').copyWith(prefixIcon: const Icon(Icons.camera_alt, color: Colors.pink)),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _youtubeUrlController,
              decoration: _inputDecoration('YouTube URL').copyWith(prefixIcon: const Icon(Icons.video_library, color: Colors.red)),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ) : Text(
          ((widget.user?.role ?? (context.read<AuthBloc>().state is AuthAuthenticated
                  ? (context.read<AuthBloc>().state as AuthAuthenticated).user.role
                  : UserRole.guest)) == UserRole.guest)
              ? 'SEND OTP'
              : 'SUBMIT',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

/*  Future<void> _handleSubmit() async {

    print('Form submitted');
     Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const VendorRequestPendingScreen()),
            );
    if (_formKey.currentState!.validate()) return;
    print('Form submitted successfully');
    FocusScope.of(context).unfocus();

    final authRepo = context.read<AuthBloc>().authRepository;
    final currentRole = widget.user?.role ?? (context.read<AuthBloc>().state is AuthAuthenticated
        ? (context.read<AuthBloc>().state as AuthAuthenticated).user.role
        : UserRole.guest);

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim();
    final address = _personalAddressController.text.trim();
    final pinCode = _personalPinCodeController.text.trim();
    final city = _personalCityController.text.trim();
    final state = _selectedPersonalState ?? '';
    final storeName = _storeNameController.text.trim();
    final storeAddress = _storeAddressController.text.trim();
    final storePinCode = _storePinCodeController.text.trim();
    final storeCity = _storeCityController.text.trim();
    final storeState = _selectedStoreState ?? '';
    final facebookUrl = _facebookUrlController.text.trim();
    final instagramUrl = _instagramUrlController.text.trim();
    final youtubeUrl = _youtubeUrlController.text.trim();
       print('Preparing to submit with role: $currentRole');
    try {
      if (currentRole == UserRole.guest) {
        await authRepo.requestVendorAsGuest(
          firstName: firstName,
          lastName: lastName,
          mobile: mobile,
          email: email.isEmpty ? null : email,
          address: address,
          pinCode: pinCode,
          city: city,
          state: state,
          storeName: storeName,
          storeAddress: storeAddress,
          storePinCode: storePinCode,
          storeCity: storeCity,
          storeState: storeState,
          facebookUrl: facebookUrl.isEmpty ? null : facebookUrl,
          instagramUrl: instagramUrl.isEmpty ? null : instagramUrl,
          youtubeUrl: youtubeUrl.isEmpty ? null : youtubeUrl,
        );
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent. Please verify.')));
        _showOtpDialog(context, mobile);
      } else {
        await authRepo.requestVendorAsCustomer(
          firstName: firstName,
          lastName: lastName,
          mobile: mobile,
          address: address,
          pinCode: pinCode,
          city: city,
          state: state,
          storeName: storeName,
          storeAddress: storeAddress,
          storePinCode: storePinCode,
          storeCity: storeCity,
          storeState: storeState,
          facebookUrl: facebookUrl.isEmpty ? null : facebookUrl,
          instagramUrl: instagramUrl.isEmpty ? null : instagramUrl,
          youtubeUrl: youtubeUrl.isEmpty ? null : youtubeUrl,
        );
        // Mark local user as vendor with PENDING status and go to Pending screen
        final current = await authRepo.loadCurrentUser();
        await authRepo.updateUser(current.id, {'role': 'vendor', 'status': 'PENDING'});
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const VendorRequestPendingScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    }
  }
*/

 Future<void> _handleSubmit() async {
  print('Form submitted');

  if (!_formKey.currentState!.validate()) return;
  print('Form submitted successfully');
  FocusScope.of(context).unfocus();

  setState(() {
    isLoading = true;
  });

  final authRepo = context.read<AuthBloc>().authRepository;
  final currentRole = widget.user?.role ?? (context.read<AuthBloc>().state is AuthAuthenticated
      ? (context.read<AuthBloc>().state as AuthAuthenticated).user.role
      : UserRole.guest);

  final firstName = _firstNameController.text.trim();
  final lastName = _lastNameController.text.trim();
  final mobile = _mobileController.text.trim();
  final email = _emailController.text.trim();
  final address = _personalAddressController.text.trim();
  final pinCode = _personalPinCodeController.text.trim();
  final city = _personalCityController.text.trim();
  final state = _selectedPersonalState ?? '';
  final storeName = _storeNameController.text.trim();
  final storeBusinessType = _storeBusinessTypeController.text.trim();
  final storeAddress = _storeAddressController.text.trim();
  final storePinCode = _storePinCodeController.text.trim();
  final storeCity = _storeCityController.text.trim();
  final storeState = _selectedStoreState ?? '';
  final facebookUrl = _facebookUrlController.text.trim();
  final instagramUrl = _instagramUrlController.text.trim();
  final youtubeUrl = _youtubeUrlController.text.trim();

  print('Preparing to submit with role: $currentRole');
  try {
    if (currentRole == UserRole.guest) {
      // 1. Request OTP
      await authRepo.requestVendorAsGuest(
        firstName: firstName,
        lastName: lastName,
        mobile: mobile,
        email: email.isEmpty ? null : email,
        address: address,
        pinCode: pinCode,
        city: city,
        state: state,
        storeName: storeName,
        storeBusinessType: storeBusinessType,
        storeAddress: storeAddress,
        storePinCode: storePinCode,
        storeCity: storeCity,
        storeState: storeState,
        facebookUrl: facebookUrl.isEmpty ? null : facebookUrl,
        instagramUrl: instagramUrl.isEmpty ? null : instagramUrl,
        youtubeUrl: youtubeUrl.isEmpty ? null : youtubeUrl,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent. Please verify.')),
      );
      _showOtpDialog(context, mobile);
      // ✅ DO NOT navigate yet. Navigation will happen in BlocListener when OTP is verified.
    } else {
      // 2. If already customer, directly request vendor
      await authRepo.requestVendorAsCustomer(
        firstName: firstName,
        lastName: lastName,
        mobile: mobile,
        address: address,
        pinCode: pinCode,
        city: city,
        state: state,
        storeName: storeName,
        storeBusinessType: storeBusinessType,
        storeAddress: storeAddress,
        storePinCode: storePinCode,
        storeCity: storeCity,
        storeState: storeState,
        facebookUrl: facebookUrl.isEmpty ? null : facebookUrl,
        instagramUrl: instagramUrl.isEmpty ? null : instagramUrl,
        youtubeUrl: youtubeUrl.isEmpty ? null : youtubeUrl,
      );

      // 3. Update local user and navigate to pending
      final current = await authRepo.loadCurrentUser();
      await authRepo.updateUser(current.id, {'role': 'vendor', 'status': 'PENDING'});
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const VendorRequestPendingScreen()),
      );
    }
  } catch (e) {
    String errorMsg = e.toString();
    if (errorMsg.startsWith('Exception:')) {
      errorMsg = errorMsg.substring(10).trim(); // "Exception:" remove
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMsg)),
    );
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}

  void _showOtpDialog(BuildContext context, String phoneNumber) {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter OTP'),
        content: TextField(
          controller: otpController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'OTP'),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              // Use guest verification API for this flow
              context.read<AuthBloc>().add(VerifyGuestOtp(phoneNumber, otpController.text));
              Navigator.pop(context);
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
  }

  // Pending dialog removed in favor of a dedicated screen.
}