import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/screens/store_setup_screen.dart';

class VendorRequestPendingScreen extends StatefulWidget {
  const VendorRequestPendingScreen({super.key});

  @override
  State<VendorRequestPendingScreen> createState() => _VendorRequestPendingScreenState();
}

class _VendorRequestPendingScreenState extends State<VendorRequestPendingScreen> {
  bool _checking = false;
  String? _error;

  Future<void> _refreshStatus() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    final repo = context.read<AuthBloc>().authRepository;
    try {
      // Prefer dedicated status endpoint
      final js = await repo.fetchVendorRequestStatus();
      final st = (js['status'] ?? '').toString().toUpperCase();
      print('store status:${st}');
      if (st == 'FORM_APPROVED') {
        final fresh = await repo.fetchCurrentUser();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => StoreSetupScreen(user: fresh)),
        );
        return;
      }
      if (st == 'REJECTED') {
        setState(() => _error = 'Your request was rejected. Please contact support or re-apply.');
        return;
      }
    } catch (e) {
      // Fallback to profile endpoint
      try {
        final fresh = await repo.fetchCurrentUser();
        final st = (fresh.status ?? '').toUpperCase();
        if (st == 'APPROVED') {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => StoreSetupScreen(user: fresh)),
          );
          return;
        }
      } catch (_) {
        setState(() => _error = 'Unable to check status. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Seller Application', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Application Submitted Successfully',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Thank you! Your request to become a seller has been received.\nYour application is currently under review.\nWe\'ll notify you once it is processed',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _checking ? null : _refreshStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _checking
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Check Status'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
