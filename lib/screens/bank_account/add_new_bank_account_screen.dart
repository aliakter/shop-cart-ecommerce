import 'package:flutter/material.dart';

class AddNewBankAccountScreen extends StatefulWidget {
  const AddNewBankAccountScreen({super.key});

  @override
  State<AddNewBankAccountScreen> createState() =>
      _AddNewBankAccountScreenState();
}

class _AddNewBankAccountScreenState extends State<AddNewBankAccountScreen> {
  final ifscController = TextEditingController();
  final accountController = TextEditingController();
  final confirmAccountController = TextEditingController();
  final holderController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(color: Colors.black),
        elevation: 0,
        title: Text(
          "Create Account",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        // toolbarHeight: 40,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: Colors.grey,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Refer to your Bank Passbook for these details",
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 26),
              // IFSC
              TextFormField(
                controller: ifscController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: "IFSC Code",
                  suffix: Text("Look Up?"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 14),
              // Account Number
              TextFormField(
                controller: accountController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: "Account Number",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 14),
              // Confirm Account Number
              TextFormField(
                controller: confirmAccountController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: "Confirm Account Number",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 14),
              // Holder Name
              TextFormField(
                controller: holderController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: "Account Holder Name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 14),
              // Phone Number
              TextFormField(
                controller: phoneController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: "Phone Number",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 34),
              Padding(
                padding: const EdgeInsets.only(left: 30, right: 30),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: "By adding a new account, you hereby accept Flipkart's ",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                    children: [
                      TextSpan(
                        text: "Terms and Conditions",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue, // highlight color
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 34),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    "ADD NEW ACCOUNT",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
