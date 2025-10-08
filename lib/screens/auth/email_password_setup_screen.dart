import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';

class EmailPasswordSetupScreen extends StatefulWidget {
  final String? initialEmail;
  const EmailPasswordSetupScreen({super.key, this.initialEmail});

  @override
  State<EmailPasswordSetupScreen> createState() => _EmailPasswordSetupScreenState();
}

class _EmailPasswordSetupScreenState extends State<EmailPasswordSetupScreen> {
  final _formKeyEmail = GlobalKey<FormState>();
  final _formKeyOtpPassword = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  String? _resetToken;
  int _step = 0; // 0: email, 1: otp+password, 2: success
  bool _sending = false;
  bool _verifyingSetting = false;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.initialEmail ?? '';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startResendTimer([int seconds = 60]) {
    setState(() => _resendIn = seconds);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendIn <= 1) {
        t.cancel();
        setState(() => _resendIn = 0);
      } else {
        setState(() => _resendIn -= 1);
      }
    });
  }

  Future<void> _sendOtp() async {
    final repo = context.read<AuthBloc>().authRepository;
    if (!_formKeyEmail.currentState!.validate()) return;

    setState(() => _sending = true);
    await Future.delayed(const Duration(seconds: 1)); // simulate API
    repo.sendVendorCredentialsOtp(_emailController.text);

    setState(() {
      _sending = false;
      _step = 1; // Move to OTP+Password screen
    });

    _startResendTimer(60);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent to your email')));
  }

  Future<void> _verifyAndSetPassword() async {
    final repo = context.read<AuthBloc>().authRepository;

    if (_otpController.text.trim().isEmpty || _passwordController.text.trim().length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid OTP and password')));
      return;
    }

    setState(() => _verifyingSetting = true);

    try {
      final response = await repo.verifyVendorCredentialsOtp(
        email: _emailController.text.trim(),
        otp: _otpController.text.trim(),
      );

      if (response.isNotEmpty) {
        _resetToken = response;
        await repo.addVendorCredentials(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          resetToken: _resetToken!,
        );
        setState(() {
          _step = 2; // Success
          _verifyingSetting = false;
        });
      }
    } catch (e) {
      setState(() => _verifyingSetting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          backgroundColor: Colors.white,
          title: _step == 2 ? const Text(
          'Application Successful',
          style: TextStyle(color: Colors.black)
      ) : const Text('Seller Dashboard Setup')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _buildStep(),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildOtpPasswordStep();
      default:
        return _buildSuccessStep();
    }
  }

  InputDecoration _dec(String hint) => InputDecoration(
    filled: true,
    fillColor: Colors.black12,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    hintText: hint,
  );

  Widget _buildEmailStep() {
    return Padding(
      key: const ValueKey('step_email'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Set your login email', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Form(
            key: _formKeyEmail,
            child: TextFormField(
              controller: _emailController,
              decoration: _dec('Email address'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return 'Required';
                if (!s.contains('@') || !s.contains('.')) return 'Invalid email';
                return null;
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sending ? null : _sendOtp,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
              child: _sending ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send OTP'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpPasswordStep() {
    return Padding(
      key: const ValueKey('step_otp_password'),
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKeyOtpPassword,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Verify OTP & Set Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('We sent a 6-digit OTP to ${_emailController.text}', style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _otpController,
              decoration: _dec('Enter OTP (123456)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              decoration: _dec('New password').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              obscureText: _obscure,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: _resendIn == 0 ? () {
                    _startResendTimer(60);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP re-sent (123456)')));
                  } : null,
                  child: Text(_resendIn == 0 ? 'Resend OTP' : 'Resend in $_resendIn s'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _verifyingSetting ? null : _verifyAndSetPassword,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                  child: _verifyingSetting ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Submit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessStep() {
    return Padding(
      key: const ValueKey('step_success'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.check_circle, color: Colors.green, size: 72),
          const SizedBox(height: 12),
          const Text('Congratulations!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Your Application Has Been Submitted Successfully',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const Text(
            'Thank you! Your vendor application has been received.\nPlease wait for 24 hours for your account to go live as a vendor.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
