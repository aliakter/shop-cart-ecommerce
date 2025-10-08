import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';
import 'package:shop_cart/screens/payment/phonepe_payment_service.dart';
import 'package:shop_cart/screens/payment/upi_app.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => PaymentScreenState();
}

class PaymentScreenState extends State<PaymentScreen> {
  String request = "";
  String appSchema = "flutterDemoApp";

  Map<String, String> headers = {};
  List<String> environmentList = <String>['SANDBOX', 'PRODUCTION'];
  bool enableLogs = true;
  Object? result;
  String environmentValue = 'SANDBOX';
  String merchantId = "PGTESTPAYUAT";
  String flowId = "03aa984a-623d-47cd-a4a1-918ee2c74d94"; // Pass the user id or the unique string
  String packageName = "com.phonepe.simulator";
  //
  // void initPhonePeSdk() {
  //   PhonePePaymentSdk.init(environmentValue, merchantId, flowId, enableLogs)
  //       .then((isInitialized) => {
  //     setState(() {
  //       result = 'PhonePe SDK Initialized - $isInitialized';
  //     })
  //   })
  //       .catchError((error) {
  //     handleError(error);
  //     return <dynamic>{};
  //   });
  // }
  //
  // void startTransaction() async {
  //   try {
  //     PhonePePaymentSdk.startTransaction(request, appSchema)
  //         .then((response) => {
  //       setState(() {
  //         if (response != null) {
  //           String status = response['status'].toString();
  //           String error = response['error'].toString();
  //           if (status == 'SUCCESS') {
  //             result = "Flow Completed - Status: Success!";
  //           } else {
  //             result =
  //             "Flow Completed - Status: $status and Error: $error";
  //           }
  //         } else {
  //           result = "Flow Incomplete";
  //         }
  //       })
  //     })
  //         .catchError((error) {
  //       handleError(error);
  //       return <dynamic>{};
  //     });
  //   } catch (error) {
  //     handleError(error);
  //   }
  // }
  //
  // void getInstalledUpiAppsForIOS() {
  //   PhonePePaymentSdk.getInstalledUpiAppsForiOS()
  //       .then((apps) => {
  //     setState(() {
  //       result = 'getUPIAppsInstalledForIOS - $apps';
  //
  //       // For Usage
  //       List<String> stringList = apps
  //           ?.whereType<
  //           String>() // Filters out null and non-String elements
  //           .toList() ??
  //           [];
  //
  //       // Check if the string value 'Orange' exists in the filtered list
  //       String searchString = 'PHONEPE';
  //       bool isStringExist = stringList.contains(searchString);
  //
  //       if (isStringExist) {
  //         print('$searchString app exist in the device.');
  //       } else {
  //         print('$searchString app does not exist in the list.');
  //       }
  //     })
  //   })
  //       .catchError((error) {
  //     handleError(error);
  //     return <dynamic>{};
  //   });
  // }
  //
  // void getInstalledApps() {
  //   if (Platform.isAndroid) {
  //     getInstalledUpiAppsForAndroid();
  //   } else {
  //     getInstalledUpiAppsForIOS();
  //   }
  // }
  //
  // void getInstalledUpiAppsForAndroid() {
  //   PhonePePaymentSdk.getUpiAppsForAndroid()
  //       .then((apps) => {
  //     setState(() {
  //       if (apps != null) {
  //         Iterable l = json.decode(apps);
  //         List<UPIApp> upiApps = List<UPIApp>.from(
  //             l.map((model) => UPIApp.fromJson(model)));
  //         String appString = '';
  //         for (var element in upiApps) {
  //           appString +=
  //           "${element.applicationName} ${element.version} ${element.packageName}";
  //         }
  //         result = 'Installed Upi Apps - $appString';
  //       } else {
  //         result = 'Installed Upi Apps - 0';
  //       }
  //     })
  //   })
  //       .catchError((error) {
  //     handleError(error);
  //     return <dynamic>{};
  //   });
  // }
  //
  // void handleError(error) {
  //   setState(() {
  //     if (error is Exception) {
  //       result = error.toString();
  //     } else {
  //       result = {"error": error};
  //     }
  //   });
  // }

  @override
  void initState() {
    super.initState();
    _configureAndInitPhonePe();
  }

  Future<void> _configureAndInitPhonePe() async {
    // Configure SDK
    PhonePePaymentService.configure(
      env: "SANDBOX", // or "PRODUCTION"
      mId: "PGTESTPAYUAT86", // Your Merchant ID
      schema: "com.example.app", // Android package name / iOS bundleId
      backendUrl: "https://your-backend.com/api", // Your backend server
    );

    // Init SDK
    final isInit = await PhonePePaymentService.init();
    debugPrint("✅ PhonePe Init: $isInit");
  }

  bool _loading = false;
  String _status = "Idle";

  Future<void> _payNow() async {
    setState(() {
      _loading = true;
      _status = "Processing...";
    });

    try {
      final success = await PhonePePaymentService.makePayment(500); // ₹500
      if (success) {
        setState(() => _status = "🎉 Payment Successful");
      } else {
        setState(() => _status = "⚠️ Payment Failed");
      }
    } on PlatformException catch (e) {
      setState(() => _status = "❌ Error: ${e.message}");
    } catch (e) {
      setState(() => _status = "❌ Unexpected error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PhonePe Payment"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _status,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _loading ? null : _payNow,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Pay ₹500"),
            ),
          ],
        ),
      ),
    );
  }
}