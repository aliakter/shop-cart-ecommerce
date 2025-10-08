import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
// import 'package:image_picker/image_picker.dart';  // use this when real picker needed

class VariantsScreen extends StatefulWidget {
  const VariantsScreen({super.key});

  @override
  State<VariantsScreen> createState() => _VariantsScreenState();
}

class _VariantsScreenState extends State<VariantsScreen> {
  File? _selectedImage;
  final _skuController = TextEditingController();
  final _weightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _heightController = TextEditingController();
  final _widthController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  String? _selectedColor;
  String? _selectedShipping;
  String? _selectedProductStatus;
  String? _selectedStockStatus;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    // gallery থেকে ইমেজ নেওয়া
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Edit Variation'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _selectedImage == null ? _pickImage : null,
                child:
                _selectedImage == null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: DottedBorder(
                    options: RectDottedBorderOptions(
                      color: Colors.grey,
                      strokeWidth: 1.5,
                      dashPattern: const [6, 4],
                      strokeCap: StrokeCap.round,
                    ),
                    child: Container(
                      width: 130,
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.upload, size: 32, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            "Upload Image",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                    : SizedBox(
                  height: 120,
                  width: 130,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: _removeImage,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text('SKU*', style: _sectionTitleStyle()),
              // For regular text field
              _buildTextField(
                _skuController,
                'Product SKU', // Hint text
                isRequired: true,
              ),
              Text('Color', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedColor,
                items: ['Green', 'Red', 'Navy'],
                hint: 'Select Color',
                onChanged: (val) => setState(() => _selectedColor = val),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('Total Weight(kg)*', style: _sectionTitleStyle())),
                  Expanded(child: Text('Total Length(kg)*', style: _sectionTitleStyle())),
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
              // Shipping Method
              Text('Shipping Method', style: _sectionTitleStyle()),
              CustomDropdown(
                value: _selectedShipping,
                items: ['Free Shipping', 'Flat Rate'],
                hint: 'Select Shipping Method',
                onChanged: (val) => setState(() => _selectedShipping = val),
              ),
              SizedBox(height: 10),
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
                          _discountPriceController,
                          '00.00',
                          isRequired: true,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
              SizedBox(height: 10),
              Text('Stock Quantity*', style: _sectionTitleStyle()),
              _buildTextField(
                _stockQuantityController,
                'Enter stock quantity',
                isRequired: true,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () {},
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () {},
                        child: Text(
                          'Save Changes',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _sectionTitleStyle() {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.grey[600],
    );
  }

  // Reusable text field builder with optional selectable behavior (chevron & onTap)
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
