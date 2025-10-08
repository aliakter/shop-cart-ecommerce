import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';

class QuickDefaultScreen extends StatefulWidget {
  const QuickDefaultScreen({super.key});

  @override
  State<QuickDefaultScreen> createState() => _QuickDefaultScreenState();
}

class _QuickDefaultScreenState extends State<QuickDefaultScreen> {
  final _productNameController = TextEditingController();
  final _skuController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountedPriceController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  final _wareHouseAddressController = TextEditingController();
  final _weightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _heightController = TextEditingController();
  final _widthController = TextEditingController();
  final _tagsController = TextEditingController();
  bool _toggle = false;
  bool _hasVariants = false;
  String? _selectedColor;
  final Random _random = Random();
  String? _selectedRMA;
  String? _selectedCategory;
  String? _selectedShipping;
  String? _selectedProductStatus;
  String? _selectedStockStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Default Setting'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildTextField(
                      _productNameController,
                      'Enter Product Name',  // Hint text
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Transform.scale(
                    scale: 0.9,
                    child: Switch(
                      value: _toggle,
                      onChanged: (value) {
                        setState(() {
                          _toggle = value;
                          if (_toggle) {
                            _productNameController.text = (_random.nextInt(100) + 1).toString();
                          } else {
                            _productNameController.clear();
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              Text('SKU*', style: _sectionTitleStyle()),
              // For regular text field
              _buildTextField(
                _skuController,
                'Product SKU', // Hint text
                isRequired: true,
              ),
              // Description
              Text('Description*', style: _sectionTitleStyle()),
              _buildTextField(_descriptionController, 'Enter Description', isRequired: true, maxLines: 2),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price', style: _sectionTitleStyle()),
                        _buildTextField(
                          _priceController,
                          '00.00',
                          isRequired: true,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Discounted Price', style: _sectionTitleStyle()),
                        _buildTextField(
                          _discountedPriceController,
                          '00.00',
                          isRequired: true,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Text('Category*', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedCategory,
                items: ['T-shirt', 'Car', 'Bus', 'Dresses', 'Footwear', 'Jewellery', 'Sarees'],
                hint: 'Select Category',
                onChanged: (val) => setState(() => _selectedCategory = val),
              ),
              SizedBox(height: 10),
              Text('Configure Variants', style: _sectionTitleStyle()),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Color', style: _sectionTitleStyle()),
                  Transform.scale(
                    scale: 0.9,
                    child: Switch(
                      value: _hasVariants,
                      onChanged: (value) {
                        setState(() {
                          _hasVariants = value;
                          if (!value) {
                            _selectedColor = null;
                          }
                        });
                      },
                      activeColor: Colors.white,
                      activeTrackColor: Colors.black,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.grey[400],
                    ),
                  ),
                ],
              ),
              // Stock
              Text('Stock Quantity*', style: _sectionTitleStyle()),
              _buildTextField(_stockQuantityController, 'Enter stock quantity', isRequired: true, keyboardType: TextInputType.number),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product
                  Expanded(child: Text('Product Status', style: _sectionTitleStyle())),
                  const SizedBox(width: 10),
                  // Stock
                  Expanded(child: Text('Stock Status', style: _sectionTitleStyle())),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomDropdown(
                      value: _selectedProductStatus,
                      items: ['Draft', 'Published', 'Hidden'],
                      hint: 'Select Status',
                      onChanged: (val) => setState(() => _selectedProductStatus = val),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomDropdown(
                      value: _selectedStockStatus,
                      items: ['In Stock', 'Out of Stock', 'Pre Order'],
                      hint: 'Select Status',
                      onChanged: (val) => setState(() => _selectedStockStatus = val),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18),
              // Warehouse Address
              Text('Warehouse address', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedShipping,
                items: ['Free Shipping', 'Flat Rate'],
                hint: 'Select address',
                onChanged: (val) => setState(() => _selectedShipping = val),
              ),
              SizedBox(height: 18),
              // Shipping Method
              Text('Shipping Method', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedShipping,
                items: ['Free Shipping', 'Flat Rate'],
                hint: 'Select Shipping Method',
                onChanged: (val) => setState(() => _selectedShipping = val),
              ),
              // RMA Option
              SizedBox(height: 18),
              Text('RMA option', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedRMA,
                items: ['Return', 'Replace', 'None'],
                hint: 'Select RMA Option',
                onChanged: (val) => setState(() => _selectedRMA = val),
              ),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('Total Weight(kg)*', style: _sectionTitleStyle())),
                  Expanded(child: Text('Total Length*', style: _sectionTitleStyle())),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      _weightController,
                      '00.00',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildTextField(
                      _lengthController,
                      'Length(cm)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('Total Height*', style: _sectionTitleStyle())),
                  Expanded(child: Text('Total Weight*', style: _sectionTitleStyle())),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      _heightController,
                      'Height(cm)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildTextField(
                      _widthController,
                      'Width(cm)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              // Tags
              Text('Tags', style: _sectionTitleStyle()),
              _buildTextField(_tagsController, 'Enter tags', isRequired: true, keyboardType: TextInputType.number),
              // Save
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    'Save',
                    style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold),),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _sectionTitleStyle() {
    return TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.grey[600]);
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hintText, {
        bool isRequired = false,
        int maxLines = 1,
        TextInputType? keyboardType,
        bool isSelectable = false,
        VoidCallback? onTap,
      }) {
    final borderColor = Colors.grey;
    final cursorColor = Colors.black;
    // enable two lines for long category paths
    final needsMultiLine = isSelectable && hintText.contains('Category') && controller.text.length > 30;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: isSelectable
            ? () {
          FocusScope.of(context).unfocus();
          onTap?.call();
        }
            : null,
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
              suffixIcon: isSelectable ? Icon(Icons.chevron_right, color: Colors.grey[600]) : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
