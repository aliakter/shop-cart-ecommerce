import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class QrCodePaymentScreen extends StatefulWidget {
  const QrCodePaymentScreen({super.key});

  @override
  State<QrCodePaymentScreen> createState() => _QrCodePaymentScreenState();
}

class _QrCodePaymentScreenState extends State<QrCodePaymentScreen> {
  // Replace with your merchant key & salt
  final String key = "JPM7Fg";
  final String salt = "TuxqAugd";

  String generateHash(String txnid, String amount, String productinfo, String firstname, String email) {
    // udf1..udf5 = empty
    String hashString = '$key|$txnid|$amount|$productinfo|$firstname|$email|||||||||||$salt';
    var bytes = utf8.encode(hashString);
    var digest = sha512.convert(bytes);
    return digest.toString();
  }

  Future<void> initiatePayUTransaction() async {
    final txnid = "txn${DateTime.now().millisecondsSinceEpoch}";
    final amount = "100.00";
    final productinfo = "Test Product";
    final firstname = "Ashish";
    final email = "kumar@example.com";

    final url = Uri.parse("https://test.payu.in/_payment");
    final hash = generateHash(txnid, amount, productinfo, firstname, email);

    final Map<String, String> data = {
      'key': key,
      'txnid': txnid,
      'amount': amount,
      'productinfo': productinfo,
      'firstname': firstname,
      'email': email,
      'phone': '934123456',
      'pg': 'DBQR',
      'bankcode': 'UPIDBQR',
      'hash': hash,
      'surl': 'https://www.example.com/success',
      'furl': 'https://www.example.com/failure',
      's2s_client_ip': '192.1.1.1',
      's2s_device_info': 'Mozilla Firefox',
      'txn_s2s_flow': '4',
      'expiry_time': '30',
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'text/plain',
        },
        body: data,
      );

      print(url);
      print(data);
      print(response.statusCode);
      print(response.body);
      print("rrrrrrrrrrrrrrrrr44: 444: ");
      if (response.statusCode == 200) {
        print("Payment Response: ${response.body}");
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Payment Response"),
            content: Text(response.body),
          ),
        );
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PayU S2S Payment")),
      body: Center(
        child: ElevatedButton(
          onPressed: initiatePayUTransaction,
          child: const Text("Pay Now via UPI QR"),
        ),
      ),
    );
  }
}
