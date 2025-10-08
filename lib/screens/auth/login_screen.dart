// Updated login_screen.dart (integrated with Bloc for OTP flow, and navigation to personal info if needed)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_even.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/screens/auth/personal_info_screen.dart';

class LoginScreen extends StatefulWidget {
  final ScrollController? scrollController;
  const LoginScreen({this.scrollController, super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool isLoading = false;
  bool showOtpField = false;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => isLoading = true);
        } else if (state is OtpSent) {
          setState(() => isLoading = false);
          setState(() => showOtpField = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP sent successfully')),
          );
        } else if (state is AuthAuthenticated) {
          setState(() => isLoading = false);
          if (state.user.firstName == null || state.user.firstName!.isEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PersonalInfoScreen(phone: _phoneController.text),
              ),
            );
          } else {
            Navigator.pop(context); // Close bottom sheet or navigate to home/chat
          }
        } else if (state is AuthError) {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
        controller: widget.scrollController, // important for DraggableScrollableSheet
        children: [
          Text(
            "Sign In",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  SizedBox(width: 8),
                  Image.asset(
                    "assets/images/india.png",
                    width: 28,
                    height: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text("+91", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "Phone Number",
                        border: InputBorder.none,
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        if (value!.length != 10) return 'Invalid mobile number';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (showOtpField) ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _otpController,
                decoration: InputDecoration(
                  hintText: "Enter OTP",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
             onPressed: isLoading ? null : () {
               if (!_formKey.currentState!.validate()) return;
               setState(() => isLoading = true);
               context.read<AuthBloc>().add(VerifyOtp(_phoneController.text, _otpController.text));
               },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.black,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      "Verify OTP",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
          ] else ...[
            ElevatedButton(
             onPressed:
              isLoading ? null : () {
                if (!_formKey.currentState!.validate()) return;
               print('is working before SendOtp');
                  setState(() => isLoading = true);
                  context.read<AuthBloc>().add(SendOtp(_phoneController.text));
                  print('is working after SendOtp');
                },
                style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.black,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      "Continue",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
          ],
          const SizedBox(height: 16),
          // Divider with text
          Row(
            children: [
              Expanded(child: Divider(thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text("or Connect With", style: TextStyle(color: Colors.grey[600])),
              ),
              Expanded(child: Divider(thickness: 1)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _circleIconButton("assets/images/google.png", () {}),
              const SizedBox(width: 16),
              _circleIconButton("assets/images/iphone.png", () {}),
            ],
          ),
          const SizedBox(height: 16),
          _termsText(),
        ],
      ),
    ));
  }

  Widget _circleIconButton(String assetPath, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Image.asset(assetPath, width: 28, height: 28),
      ),
    );
  }

  Widget _termsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(color: Colors.black),
        children: [
          TextSpan(text: "By continuing, you agree to our "),
          TextSpan(
            text: "Terms of Use",
            style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
          ),
          TextSpan(text: " and "),
          TextSpan(
            text: "Privacy Policy",
            style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
          ),
        ],
      ),
    );
  }
}
