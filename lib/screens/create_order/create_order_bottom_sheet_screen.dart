import 'package:flutter/material.dart';

class CreateOrderBottomSheetScreen extends StatefulWidget {
  const CreateOrderBottomSheetScreen({super.key});

  @override
  State<CreateOrderBottomSheetScreen> createState() => _CreateOrderBottomSheetScreenState();
}

class _CreateOrderBottomSheetScreenState extends State<CreateOrderBottomSheetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productSearchController = TextEditingController();
  final _mobileNumberController = TextEditingController();
  final _whNumberController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _shippingCityController = TextEditingController();
  final _shippingStateController = TextEditingController();
  final _shippingAddressController = TextEditingController();
  final _billingPinCodeController = TextEditingController();
  final _billingCityController = TextEditingController();
  final _billingStateController = TextEditingController();
  final _billingAddressController = TextEditingController();
  final _applyCouponCodeController = TextEditingController();
  String? selectedPayment = "Cash on Delivery";
  bool _isCopyShipping = false;
  bool isWhatsappNumberCopyShipping = false;

  @override
  void dispose() {
    super.dispose();
    _mobileNumberController.dispose();
    _whNumberController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _pinCodeController.dispose();
    _shippingCityController.dispose();
    _shippingStateController.dispose();
    _shippingAddressController.dispose();
    _billingPinCodeController.dispose();
    _billingCityController.dispose();
    _billingStateController.dispose();
    _billingAddressController.dispose();
    _applyCouponCodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
        builder: (context, setInnerState) {
          return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.9,
              minChildSize: 0.6,
              maxChildSize: 0.90,
              builder: (context, scrollController) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(14),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Customer Details"),
                              _customerDetailsForm(),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Shipping Address"),
                              _shippingAddressForm(),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isCopyShipping = !_isCopyShipping;
                                  });
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Checkbox(
                                      value: _isCopyShipping,
                                      onChanged: (val) {
                                        setState(() {
                                          _isCopyShipping = val ?? false;
                                        });
                                      },
                                      materialTapTargetSize: MaterialTapTargetSize
                                          .shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    Expanded(
                                      child: Text(
                                        "Copy shipping address to billing address",
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 6),
                            ],
                          ),
                        ),
                        if (!_isCopyShipping)...[
                          SizedBox(height: 14),
                          _boxContainer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionTitle("Billing Address"),
                                SizedBox(height: 10),
                                _billingAddressForm(),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Products"),
                              _buildTextField(
                                _productSearchController,
                                'Search product by name or code',
                                prefixIcon: Icon(
                                    Icons.search_rounded, color: Colors.grey),
                                isRequired: true,
                              ),
                              _productCard(
                                  true,
                                  "assets/images/Tracker-vs-Smartwatch.png",
                                  "Printed Black Sweatshirt",
                                  "PROD003",
                                  "₹200",
                                  "₹240",
                                  "70% OFF",
                                  "Seller A"),
                              _productCard(
                                  true,
                                  "assets/images/Bluetooth_Headphone.jpeg",
                                  "Lavie Rice Brightening Face Wash",
                                  "PROD006",
                                  "₹1399",
                                  "₹1699",
                                  "82% OFF",
                                  "Seller B"),
                              _productCard(
                                  true,
                                  "assets/images/Gaming_mouse.png",
                                  "Canvas School Bag - Unisex",
                                  "PROD008",
                                  "₹100",
                                  "₹230",
                                  "10% OFF",
                                  "Jack"),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment
                                    .spaceBetween,
                                children: [
                                  _textFiledTitle("Apply Coupon Code"),
                                  TextButton(
                                    onPressed: () {},
                                    child: Text("View Coupons"),
                                  ),
                                ],
                              ),
                              _buildTextField(
                                _applyCouponCodeController,
                                "Choose coupon",
                                isRequired: true,
                              ),
                              SizedBox(height: 4),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Price Details"),
                              _priceDetails(),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                        _boxContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Select Payment Method"),
                              _paymentOptions(),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: Colors.black,
                            ),
                            child: Text("Place Order", style: TextStyle(
                                fontSize: 16, color: Colors.white)),
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
          );
        },
    );
  }

  Widget _boxContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(left: 14, right: 14, top: 14, bottom: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
    );
  }

  Widget _textFiledTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    );
  }

  Widget _customerDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _textFiledTitle("Mobile Number*"),
            GestureDetector(
              onTap: () {
                setState(() {
                  isWhatsappNumberCopyShipping = !isWhatsappNumberCopyShipping;
                });
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: isWhatsappNumberCopyShipping,
                    onChanged: (val) {
                      setState(() {
                        isWhatsappNumberCopyShipping = val ?? false;
                      });
                    },
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  // Text(
                  //   "Copy mobile number to Whatsapp Number",
                  //   overflow: TextOverflow.ellipsis,
                  // ),
                ],
              ),
            ),
          ],
        ),
        _buildTextField(
          _mobileNumberController,
          'Enter mobile number',
          isRequired: true,
        ),
        if (!isWhatsappNumberCopyShipping)...[
          _textFiledTitle("Whatsapp Number*"),
          _buildTextField(
            _whNumberController,
            'Enter whatsapp number',
            isRequired: true,
          ),
        ],
        _textFiledTitle("Email*"),
        _buildTextField(
          _emailController,
          'Enter email',
          isRequired: true,
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("First Name*"),
                  _buildTextField(
                    _firstNameController,
                    'Enter first name',
                    isRequired: true,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("Last Name*"),
                  _buildTextField(
                    _lastNameController,
                    'Enter last name',
                    isRequired: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _shippingAddressForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textFiledTitle("PIN Code"),
        _buildTextField(
          _pinCodeController,
          'PIN Code',
          isRequired: true,
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("City"),
                  _buildTextField(
                    _shippingCityController,
                    'City',
                    isRequired: true,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("State"),
                  _buildTextField(
                    _shippingStateController,
                    'State',
                    isRequired: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        _textFiledTitle("Address*"),
        _buildTextField(
          _shippingAddressController,
          'Address',
          maxLines: 4,
          isRequired: true,
        ),
      ],
    );
  }

  Widget _billingAddressForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _textFiledTitle("PIN Code"),
        _buildTextField(
          _pinCodeController,
          'PIN Code',
          isRequired: true,
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("City"),
                  _buildTextField(
                    _shippingCityController,
                    'City',
                    isRequired: true,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _textFiledTitle("State"),
                  _buildTextField(
                    _shippingStateController,
                    'State',
                    isRequired: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        _textFiledTitle("Address"),
        _buildTextField(
          _shippingAddressController,
          'Address',
          maxLines: 4,
          isRequired: true,
        ),
      ],
    );
  }

  Widget _productCard(bool newProduct, String imageUrl, String name, String productId, String price, String discount, String offPercent, String seller) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                imageUrl,
                height: 95,
                width: 70,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text("Product Id: $productId"),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: price,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(text: "  "), // gap
                        TextSpan(
                          text: discount,
                          style: TextStyle(
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        TextSpan(text: "  "), // gap
                        TextSpan(
                          text: offPercent,
                          style: TextStyle(
                            color: Colors.green.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text("Color: Green • Size: 40", style: TextStyle(color: Colors.black)),
                  Text("Sold by: $seller", style: TextStyle(color: Colors.grey)),
                  Row(
                    children: [
                      IconButton(onPressed: () {}, icon: Icon(Icons.remove_circle_outline)),
                      Text("1"),
                      IconButton(onPressed: () {}, icon: Icon(Icons.add_circle_outline)),
                      Spacer(),
                      if(newProduct == true)
                        TextButton(onPressed: () {}, child: Text("Add")),
                      if(newProduct == false)
                        TextButton(onPressed: () {}, child: Text("Remove"))
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _priceDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _priceRow("Bag Total", "₹1699"),
        _priceRow("Bag Discount", "-70"),
        _priceRow("Coupon Discount", "-10"),
        _priceRow("Shipping Fee", "Free", isFree: true),
        Divider(),
        _priceRow("Grand Total", "₹1699", bold: true),
        SizedBox(height: 8),
      ],
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false, bool isFree = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: isFree ? Colors.green : Colors.black)),
        ],
      ),
    );
  }

  Widget _paymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioListTile<String>(
          title: Text("Cash on Delivery"),
          value: "Cash on Delivery",
          groupValue: selectedPayment,
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity(horizontal: 0, vertical: -4),
          onChanged: (val) => setState(() => selectedPayment = val),
        ),
        RadioListTile<String>(
          title: Text("Payment on QR"),
          value: "Payment on QR",
          groupValue: selectedPayment,
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity(horizontal: 0, vertical: -4),
          onChanged: (val) => setState(() => selectedPayment = val),
        ),
        RadioListTile<String>(
          title: Text("Payments on link"),
          value: "Payments on link",
          groupValue: selectedPayment,
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity(horizontal: 0, vertical: -4),
          onChanged: (val) => setState(() => selectedPayment = val),
        ),
      ],
    );
  }

  // Reusable text field builder with optional selectable behavior (chevron & onTap)
  Widget _buildTextField(
      TextEditingController controller,
      String hintText, {
        bool isRequired = false,
        int maxLines = 1,
        TextInputType? keyboardType,
        Widget? prefixIcon,
        bool isSelectable = false,
        VoidCallback? onTap,
      }) {
    final borderColor = Colors.grey;
    final cursorColor = Colors.black;
    // enable two lines for long category paths
    final needsMultiLine =
        isSelectable &&
            hintText.contains('Category') &&
            controller.text.length > 30;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: isSelectable
            ? () {
          FocusScope.of(context).unfocus();
          onTap?.call();
        } : null,
        child: IgnorePointer(
          ignoring: isSelectable,
          child: TextFormField(
            controller: controller,
            cursorColor: cursorColor,
            maxLines: needsMultiLine ? 2 : maxLines,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[500]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor),
              ),
              filled: true,
              fillColor: isSelectable ? Colors.grey[50] : Colors.white,
              prefixIcon: prefixIcon,
              suffixIcon: isSelectable
                  ? Icon(Icons.chevron_right, color: Colors.grey[600])
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            keyboardType: keyboardType,
            validator: isRequired
                ? (value) {
              if (value == null || value.isEmpty) {
                return 'This field is required';
              }
              return null;
            }
                : null,
            readOnly: isSelectable,
            style: const TextStyle(color: Colors.black, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
