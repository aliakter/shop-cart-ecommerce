import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

class PhonePePaymentService {
  // ✅ Singleton instance
  static final PhonePePaymentService _instance =
  PhonePePaymentService._internal();

  factory PhonePePaymentService() => _instance;

  PhonePePaymentService._internal();

  // ✅ Config variables
  static String environment = "SANDBOX"; // or "PRODUCTION"
  static String merchantId = "PGTESTPAYUAT86"; // Your Merchant ID
  static String appSchema = "com.example.app";
  static String backendBaseUrl = "http://localhost:3000/api";

  static bool _isInitialized = false;

  /// Set config (call once at app start)
  static void configure({
    required String env,
    required String mId,
    required String schema,
    required String backendUrl,
  }) {
    environment = env;
    merchantId = mId;
    appSchema = schema;
    backendBaseUrl = backendUrl;
  }

  /// Initialize PhonePe SDK
  static Future<bool> init() async {
    try {
      final String flowId = DateTime.now().microsecondsSinceEpoch.toString();
      const bool enableLogs = true;

      _isInitialized = await PhonePePaymentSdk.init(
        environment,
        merchantId,
        flowId,
        enableLogs,
      );
      return _isInitialized;
    } catch (e) {
      debugPrint("PhonePe SDK init error: $e");
      _isInitialized = false;
      return false;
    }
  }

  /// Create order & get token from backend
  static Future<Map<String, dynamic>?> _fetchOrderToken(double amount) async {
    try {
      final response = await http.post(
        Uri.parse("$backendBaseUrl/createOrder"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"amount": amount}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {"orderId": data["orderId"], "token": data["token"]};
      } else {
        debugPrint("Backend error: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error fetching token: $e");
    }
    return null;
  }

  /// Make payment (returns true if success, false otherwise)
  static Future<bool> makePayment(double amount) async {
    if (!_isInitialized) {
      debugPrint("❌ PhonePe SDK not initialized");
      return false;
    }

    try {
      // 1. Get token & orderId from backend
      final orderData = await _fetchOrderToken(amount);
      if (orderData == null) return false;

      final orderId = orderData["orderId"];
      final token = orderData["token"];

      // 2. Build request payload
      final Map<String, dynamic> payload = {
        "orderId": "rfsdfwe323424",
        "merchantId": merchantId,
        "token": token,
        "paymentMode": {"type": "PAY_PAGE"},
      };
      final String request = jsonEncode(payload);

      // 3. Start transaction
      final result = await PhonePePaymentSdk.startTransaction(
        request,
        appSchema,
      );

      if (result != null) {
        final status = result["status"]?.toString() ?? "FAILED";
        final error = result["error"]?.toString() ?? "";

        if (status == "SUCCESS") {
          debugPrint("✅ Payment Success: $result");
          return true;
        } else {
          debugPrint("⚠️ Payment Failed: $error");
          return false;
        }
      }
      return false;
    } catch (e) {
      debugPrint("Payment error: $e");
      return false;
    }
  }
}