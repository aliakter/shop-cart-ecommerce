import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/product/product_bloc.dart';
import 'package:shop_cart/blocs/product/product_event.dart';
import 'package:shop_cart/blocs/product/product_state.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
import 'package:shop_cart/data/category_data.dart';
import 'package:shop_cart/models/address.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/models/category.dart';
import 'package:shop_cart/models/product.dart';
import 'package:shop_cart/components/add_product_options_sheet.dart';
import 'package:shop_cart/screens/add_product/variants_screen.dart';
import 'package:shop_cart/screens/address/choose_address_selection_screen.dart';
import 'package:shop_cart/screens/add_product/category_selection_screen.dart';
import 'package:shop_cart/screens/add_product/color_selection_screen.dart';

class AddProductScreen extends StatefulWidget {
  final bool showImagePickerImmediately;
  final File? initialImage;
  final Product? existingProduct;

  const AddProductScreen({
    super.key,
    this.showImagePickerImmediately = false,
    this.initialImage,
    this.existingProduct,
  });

  @override
  AddProductScreenState createState() => AddProductScreenState();
}

class AddProductScreenState extends State<AddProductScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  late TextEditingController _stockController;
  late TextEditingController _msrpController;
  late TextEditingController _offerPriceController;
  late TextEditingController _lengthController;
  late TextEditingController _widthController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  final _tagsController = TextEditingController();
  bool _isNew = true;
  bool _hasVariants = false;
  bool _isBottomSheetVisible = false;
  String? _selectedColor;
  Address? _selectedAddress;
  String? _selectedProductStatus;
  String? _selectedStockStatus;
  String? _selectedShipping;
  String? _selectedRMA;
  late TabController _tabController;
  final List<String> _colors = [
    'Aliceblue',
    'Antiquewhite',
    'Aquamarine',
    'Azure',
    'Beige',
    'Bisque',
    'Black',
    'Blanchedalmond',
    'Blue',
    'Blueviolet',
    'Brown',
    'Burlywood',
    'Cadetblue',
    'Chartreuse',
    'Chocolate',
    'Coral',
    'Cornflowerblue',
    'Cornsilk',
    'Crimson',
    'Cyan',
    'Darkblue',
    'Darkcyan',
    'Darkgoldenrod',
    'Darkgray',
    'Darkgreen',
    'Darkgrey',
    'Darkkhaki',
    'Darkmagenta',
    'Darkolivegreen',
    'Darkorange',
    'Darkorchid',
    'Darkred',
    'Darksalmon',
    'Darkseagreen',
    'Darkslateblue',
    'Darkslategray',
    'Darkslategrey',
    'Darkturquoise',
    'Darkviolet',
    'Deeppink',
    'Deepskyblue',
    'Dimgray',
    'Dimgrey',
    'Dodgerblue',
    'Firebrick',
    'Floralwhite',
    'Forestgreen',
    'Fuchsia',
    'Gainsboro',
    'Ghostwhite',
    'Gold',
    'Goldenrod',
    'Gray',
    'Green',
    'Greenyellow',
    'Grey',
    'Honeydew',
    'Hotpink',
    'Indianred',
    'Indigo',
    'Ivory',
    'Khaki',
    'Lavender',
    'Lavenderblush',
    'Lawngreen',
    'Lemonchiffon',
    'Lightblue',
    'Lightcoral',
    'Lightcyan',
    'Lightgoldenrodyellow',
    'Lightgray',
    'Lightgreen',
    'Lightgrey',
    'Lightpink',
    'Lightsalmon',
    'Lightseagreen',
    'Lightskyblue',
    'Lightslategray',
    'Lightslategrey',
    'Lightsteelblue',
    'Lightyellow',
    'Lime',
    'Limegreen',
    'Linen',
    'Magenta',
    'Maroon',
    'Mediumaquamarine',
    'Mediumblue',
    'Mediumorchid',
    'Mediumpurple',
    'Mediumseagreen',
    'Mediumslateblue',
    'Mediumspringgreen',
    'Mediumturquoise',
    'Mediumvioletred',
    'Midnightblue',
    'Mintcream',
    'Mistyrose',
    'Moccasin',
    'Navajowhite',
    'Navy',
    'Oldlace',
    'Olive',
    'Olivedrab',
    'Orange',
    'Orangered',
    'Orchid',
    'Palegoldenrod',
    'Palegreen',
    'Paleturquoise',
    'Palevioletred',
    'Papayawhip',
    'Peachpuff',
    'Peru',
    'Pink',
    'Plum',
    'Powderblue',
    'Purple',
    'Red',
    'Rosybrown',
    'Royalblue',
    'Saddlebrown',
    'Salmon',
    'Sandybrown',
    'Seagreen',
    'Seashell',
    'Sienna',
    'Silver',
    'Skyblue',
    'Slateblue',
    'Slategray',
    'Slategrey',
    'Snow',
    'Springgreen',
    'Steelblue',
    'Tan',
    'Teal',
    'Thistle',
    'Tomato',
    'Turquoise',
    'Violet',
    'Wheat',
    'White',
    'Whitesmoke',
    'Yellow',
    'Yellowgreen',
  ];
  final List<File> _imageFiles = [];
  List<String> _imageUrls = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.initialImage != null) {
      _imageFiles.add(widget.initialImage!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.showImagePickerImmediately) {
        _showImagePicker();
      }
    });
    // Initialize category controller only once
    _categoryController = TextEditingController(
      text: widget.existingProduct != null
          ? [widget.existingProduct!.category, if (widget.existingProduct!.subCategory != null)widget.existingProduct!.subCategory,].join(' > ')
          : '',
    );
    _nameController = TextEditingController(
      text: widget.existingProduct?.title ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.existingProduct?.category ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingProduct?.description ?? '',
    );
    _stockController = TextEditingController(
      text: widget.existingProduct?.stockQuantity.toString() ?? '',
    );
    _msrpController = TextEditingController(
      text: widget.existingProduct?.msrp.toString() ?? '',
    );
    _offerPriceController = TextEditingController(
      text: widget.existingProduct?.price.toString() ?? '',
    );
    _lengthController = TextEditingController(
      text: widget.existingProduct?.length?.toString() ?? '',
    );
    _widthController = TextEditingController(
      text: widget.existingProduct?.width?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: widget.existingProduct?.height?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.existingProduct?.weight?.toString() ?? '',
    );
    _isNew = widget.existingProduct?.isNew ?? true;
    _hasVariants = widget.existingProduct?.hasVariants ?? false;
    _selectedColor = widget.existingProduct?.color;
    _imageUrls = widget.existingProduct?.imageUrls ?? [];
    if (widget.existingProduct != null) {
      _selectedAddress = Address(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}', // Temporary ID
        contactName: widget.existingProduct!.contactName ?? 'Unknown',
        contactPhone: widget.existingProduct!.contactPhone ?? '',
        address: widget.existingProduct!.address,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _stockController.dispose();
    _msrpController.dispose();
    _offerPriceController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _showImagePicker() async {
    setState(() => _isBottomSheetVisible = true);
    await showAddProductOptionsSheet(
      context,
      existingProduct: widget.existingProduct,
      onImageSelected: (File? image) {
        if (image != null) {
          setState(() {
            _imageFiles.add(image); // Add to image list
            _isBottomSheetVisible = false;
          });
        }
      },
    );
    if (mounted) {
      setState(() => _isBottomSheetVisible = false);
    }
  }

  static final productStatus = ["draft", "published", "hidden"];
  static final stockStatus = ["in stock", "out of stock", "none"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(widget.existingProduct != null ? 'Edit Product' : 'Add Product'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Basic Info"),
            Tab(text: "Variants"),
          ],
        ),
        actions: [IconButton(icon: Icon(Icons.check), onPressed: _submitProduct)],
      ),
      body: BlocListener<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductOperationSuccess) {
            Navigator.pop(context); // Close loading dialog
            Navigator.pop(context); // Close product screen
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  widget.existingProduct != null
                      ? 'Product updated successfully!'
                      : 'Product added successfully!',
                ),
              ),
            );
          } else if (state is ProductOperationFailure) {
            Navigator.pop(context); // Close loading dialog
            ScaffoldMessenger.of(context,).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        child: TabBarView(
          controller: _tabController,
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Image
                    _buildImageSlider(),
                    SizedBox(height: 20),
                    // Basic Info
                    Text('Product Name*', style: _sectionTitleStyle()),
                    // For regular text field
                    _buildTextField(
                      _nameController,
                      'Enter Product Name', // Hint text
                      isRequired: true,
                    ),
                    Text('SKU*', style: _sectionTitleStyle()),
                    // For regular text field
                    _buildTextField(
                      _nameController,
                      'Product SKU', // Hint text
                      isRequired: true,
                    ),
                    Text('Description*', style: _sectionTitleStyle()),
                    _buildTextField(
                      _descriptionController,
                      'Enter Description',
                      isRequired: true,
                      maxLines: 2,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Price', style: _sectionTitleStyle()),
                              _buildTextField(
                                _offerPriceController,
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
                                _offerPriceController,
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
                    _buildTextField(
                      _categoryController,
                      'Select Category', // Hint text
                      isRequired: true,
                      isSelectable: true,
                      onTap: _showCategorySelectionDialog,
                    ),
                    // Variants
                    Text('Configure Varients', style: _sectionTitleStyle()),
                    _buildColorSelector(),
                    SizedBox(height: 10),
                    Text('Stock Quantity*', style: _sectionTitleStyle()),
                    _buildTextField(
                      _msrpController,
                      'Enter stock quantity',
                      isRequired: true,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                    SizedBox(height: 12),
                    // Shipping Method
                    Text('Shipping Method', style: _sectionTitleStyle()),
                    CustomDropdown(
                      value: _selectedShipping,
                      items: ['Free Shipping', 'Flat Rate'],
                      hint: 'Select Shipping Method',
                      onChanged: (val) => setState(() => _selectedShipping = val),
                    ),
                    SizedBox(height: 10),
                    // Warehouse Address
                    Text('Warehouse address', style: _sectionTitleStyle()),
                    CustomDropdown(
                      value: _selectedShipping,
                      items: ['Free Shipping', 'Flat Rate'],
                      hint: 'Select address',
                      onChanged: (val) => setState(() => _selectedShipping = val),
                    ),
                    SizedBox(height: 10),
                    // RMA Option
                    Text('RMA option', style: _sectionTitleStyle()),
                    CustomDropdown(
                      value: _selectedRMA,
                      items: ['Return', 'Replace', 'None'],
                      hint: 'Select RMA Option',
                      onChanged: (val) => setState(() => _selectedRMA = val),
                    ),
                    SizedBox(height: 10),
                    // Dimensions
                    Text(
                      'Weight & Dimensions',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text('Total Weight(kg)*', style: _sectionTitleStyle()),
                    _buildTextField(
                      _weightController,
                      '00.00',
                      keyboardType: TextInputType.number,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            _lengthController,
                            'Length(cm)',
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
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            _heightController,
                            'Heigh(cm)',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    // Tags
                    Text('Tags', style: _sectionTitleStyle()),
                    _buildTextField(_tagsController, 'Enter tags', isRequired: true, keyboardType: TextInputType.number),
                    SizedBox(height: 20),
                    _buildSubmitButton(),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: productStatus.length,
                    padding: EdgeInsets.zero,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.only(left: 10, right: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400, width: 1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    "assets/images/eco_tee.webp",
                                    fit: BoxFit.cover,
                                    width: 90,
                                    height: 94,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Product Name: Saree 503", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      _buildDetailRow("Color: Blue  Size: L"),
                                      _buildDetailRow("SKU: JHGF-BLU"),
                                      _buildDetailRow("1000 - 1200", type: "price"),
                                      _buildDetailRow("Stock: 1 units"),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      height: 30,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.grey.shade800,
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(builder: (_) => VariantsScreen()),
                                          );
                                        },
                                        child: Text(
                                          'Edit',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    _buildDetailRow(stockStatus[index], type: "stock"),
                                    SizedBox(height: 6),
                                    _buildDetailRow(productStatus[index], type: "stock"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Helper method for consistent rows
  /// 🔹 Helper method for consistent rows with optional background/status
  Widget _buildDetailRow(String value, {String? type}) {
    // type: "price", "stock", or null
    if (type == 'price') {
      // Try splitting by '-' first
      List<String> parts = value.contains('-')
          ? value.split('-')
          : value.split(' '); // fallback for space

      // If only one part exists, just show it
      final oldPrice = parts.length > 0 ? parts[0].trim() : '';
      final newPrice = parts.length > 1 ? parts[1].trim() : '';

      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          children: [
            if (oldPrice.isNotEmpty)
              Text(
                '₹$oldPrice',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  decoration: newPrice.isNotEmpty
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (newPrice.isNotEmpty) const SizedBox(width: 6),
            if (newPrice.isNotEmpty)
              Text(
                '₹$newPrice',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      );
    } else if (type == 'stock') {
      // value could be "In Stock", "Draft", "Out of Stock" etc.
      Color bgColor;
      Color textColor;
      switch (value.toLowerCase()) {
        case 'in stock':
          bgColor = Colors.green.shade100;
          textColor = Colors.black;
          break;
        case 'out of stock':
          bgColor = Colors.red.shade100;
          textColor = Colors.black;
          break;
        case 'pre order':
          bgColor = Colors.red.shade100;
          textColor = Colors.black;
          break;
        case 'draft':
          bgColor = Colors.grey.shade300;
          textColor = Colors.black;
          break;
        case 'published':
          bgColor = Colors.cyan.shade100;
          textColor = Colors.black;
          break;
        case 'hidden':
          bgColor = Colors.orange.shade100;
          textColor = Colors.black;
          break;
        default:
          bgColor = Colors.grey.shade200;
          textColor = Colors.grey.shade800;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            children: [
              TextSpan(
                text: value.isNotEmpty ? value[0].toUpperCase() : '',
                style: TextStyle(
                  fontSize: 14, // bigger size
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              TextSpan(
                text: value.length > 1 ? value.substring(1) : '',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Default text row
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            children: [
              TextSpan(
                text: value.isNotEmpty ? value[0].toUpperCase() : '', // first char
                style: TextStyle(
                  fontSize: 14, // bigger size
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              TextSpan(
                text: value.length > 1 ? value.substring(1) : '', // rest of the string
                style: TextStyle(
                  fontSize: 14, // normal size
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  // For horizontal image slider when multiple images are selected
  Widget _buildImageSlider() {
    return Opacity(
      opacity: _isBottomSheetVisible ? 0.5 : 1.0,
      child: SizedBox(
        height: 100, // Constrain the height
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _imageFiles.length + 1, // +1 for add button
          itemBuilder: (context, index) {
            if (index == _imageFiles.length) {
              return Container(
                width: 100,
                margin: EdgeInsets.only(right: 8),
                child: Stack(
                  clipBehavior: Clip.none, // Allow overflow
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo, size: 50, color: Colors.grey[500]),
                        ],
                      ),
                    ),
                    Positioned(
                      right: -6, // Adjust to be partially outside
                      bottom: -6, // Adjust to be partially outside
                      child: GestureDetector(
                        onTap: _showImagePicker,
                        child: Container(
                          width: 25,
                          height: 25,
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Container(
              width: 100, // Fixed width for the container
              height: 100, // Fixed height for the container
              margin: EdgeInsets.only(right: 8),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // This container ensures the image fills the available space
                  SizedBox(
                    width: double.infinity, // Take all available width
                    height: double.infinity, // Take all available height
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _imageFiles[index],
                        fit: BoxFit.cover,
                        // This should make image fill the space
                        width: double.infinity,
                        // Explicitly set to fill
                        height: double.infinity, // Explicitly set to fill
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: GestureDetector(
                      onTap: () => setState(() => _imageFiles.removeAt(index)),
                      child: Container(
                        width: 25, // Explicit width
                        height: 25, // Explicit height
                        decoration: BoxDecoration(
                          color: Colors.white60,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black87, width: 2),
                        ),
                        child: Icon(Icons.close, color: Colors.black87, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8),
        Row(
          children: [
            Transform.scale(
              scale: 0.8,
              // Adjust this value to make it smaller (0.8 = 80% of original size)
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
            Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
            Spacer(),
            if (_hasVariants) ...[
              InkWell(
                onTap: () async {
                  final selectedColor = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => ColorSelectionScreen(
                            selectedColor: _selectedColor,
                            colors: _colors,
                          ),
                    ),
                  );
                  if (selectedColor != null) {
                    setState(() {
                      _selectedColor = selectedColor;
                    });
                  }
                },
                child: Row(
                  children: [
                    Text(
                      _selectedColor ?? 'Choose',
                      style: TextStyle(color: _selectedColor != null ? Colors.black : Colors.grey),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // Update the _buildAddressSection method
  Widget _buildAddressSection() {
    final hasAddress = _selectedAddress != null;
    final addressText = hasAddress
            ? '${_selectedAddress!.contactName}\n${_selectedAddress!.contactPhone}\n${_selectedAddress!.address}'
            : '';
    // Calculate lines needed (minimum 1, maximum 3)
    final lineCount = addressText.split('\n').length;
    final maxLines = lineCount.clamp(1, 3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Warehouse Address*', style: _sectionTitleStyle()),
        InkWell(
          onTap: _showAddressSelectionDialog,
          child: IgnorePointer(
            child: TextFormField(
              controller: TextEditingController(text: addressText),
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: 'Select Address',
                hintStyle: TextStyle(color: Colors.grey[500]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                filled: true,
                fillColor: Colors.grey[50],
                suffixIcon: Icon(Icons.chevron_right, color: Colors.grey[600]),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              style: TextStyle(color: Colors.black),
              readOnly: true,
              validator: (value) {
                if (_selectedAddress == null) {
                  return 'Please select an address';
                }
                return null;
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddressSelectionDialog() async {
    // Open address selection which returns a User
    final selectedUser = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (context) => ChooseAddressSelectionScreen(
              selectedUser: null,
              onSetDefault: (user) {
                debugPrint('Set default address for user: ${user.id}');
              },
              onEdit: (user) {
                debugPrint('Edit address for user: ${user.id}');
              },
              onDelete: (user) {
                debugPrint('Delete address for user: ${user.id}');
              },
            ),
      ),
    );

    if (selectedUser != null && mounted) {
      final fullName = '${selectedUser.firstName ?? ''} ${selectedUser.lastName ?? ''}'.trim();
      final parts = <String>[];
      if ((selectedUser.address ?? '').isNotEmpty) {
        parts.add(selectedUser.address!);
      }
      if ((selectedUser.city ?? '').isNotEmpty) parts.add(selectedUser.city!);
      if ((selectedUser.state ?? '').isNotEmpty) parts.add(selectedUser.state!);
      if ((selectedUser.pinCode ?? '').isNotEmpty) {
        parts.add(selectedUser.pinCode!);
      }
      final addressLine = parts.join(', ');
      setState(() {
        _selectedAddress = Address(
          id: selectedUser.id,
          contactName: fullName.isNotEmpty
                  ? fullName
                  : (selectedUser.username ?? 'User'),
          contactPhone: selectedUser.phone ?? '',
          address: addressLine,
          isDefault: true,
        );
      });
    }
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

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade600,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _submitProduct,
                child: Text(
                  'Save & Add Another',
                  style: TextStyle(
                    fontSize: 16,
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
                onPressed: _submitProduct,
                child: Text(
                  widget.existingProduct != null ? 'Update Product' : 'Save Product',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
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

  Future<void> _showCategorySelectionDialog() async {
    final categories = CategoryData.getCategories();
    // Parse existing path if editing
    List<Category>? existingPath;
    if (_categoryController.text.isNotEmpty) {
      existingPath = _findCategoryPath(
        categories,
        _categoryController.text.split(' > '),
      );
      if (existingPath != null) {
        debugPrint('Existing path: ${existingPath.map((e) => e.name).join(' > ')}');
      }
    }
    final selectedPath = await Navigator.push<List<Category>>(
      context,
      MaterialPageRoute(builder: (context) => CategorySelectionScreen(
        initialCategories: categories,
        selectedPath: existingPath,
      ),
        fullscreenDialog: true,
      ),
    );
    if (selectedPath != null && mounted) {
      setState(() {
        _categoryController.text = selectedPath.map((c) => c.name).join(' > ');
        debugPrint('Selected path: ${_categoryController.text}');
      });
    }
  }

  List<Category>? _findCategoryPath(
    List<Category> categories,
    List<String> path,
  ) {
    if (path.isEmpty) return null;
    for (final category in categories) {
      if (category.name == path.first) {
        if (path.length == 1) {
          return [category];
        }
        final subPath = _findCategoryPath(
          category.subcategories,
          path.sublist(1),
        );
        if (subPath != null) {
          return [category, ...subPath];
        }
      }
    }
    return null;
  }

  void _submitProduct() {
    if (_formKey.currentState!.validate()) {
      final categoryPath = _categoryController.text.split(' > ');
      final category = categoryPath.first;
      final subCategory = categoryPath.length > 1 ? categoryPath.sublist(1).join(' > ') : null;
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text(
                widget.existingProduct != null
                    ? 'Updating Product...'
                    : 'Posting Product...',
              ),
            ],
          ),
        ),
      );

      // Create product object
      final product = Product(
        id: widget.existingProduct?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        vendorId: 'current_vendor_id',
        // Should be replaced with actual vendor ID
        title: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_offerPriceController.text),
        msrp: double.parse(_msrpController.text),
        imageUrls: _imageUrls,
        category: category,
        subCategory: subCategory,
        isNew: _isNew,
        hasVariants: _hasVariants,
        color: _selectedColor,
        stockQuantity: int.parse(_stockController.text),
        address: _selectedAddress?.address ?? '',
        contactName: _selectedAddress?.contactName ?? '',
        contactPhone: _selectedAddress?.contactPhone ?? '',
        length: _lengthController.text.isNotEmpty
                ? double.parse(_lengthController.text)
                : null,
        width: _widthController.text.isNotEmpty
                ? double.parse(_widthController.text)
                : null,
        height: _heightController.text.isNotEmpty
                ? double.parse(_heightController.text)
                : null,
        weight: _weightController.text.isNotEmpty
                ? double.parse(_weightController.text)
                : null,
        createdAt: widget.existingProduct?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isFeatured: widget.existingProduct?.isFeatured ?? false,
        rating: widget.existingProduct?.rating,
        reviewCount: widget.existingProduct?.reviewCount,
      );

      // Dispatch event
      if (widget.existingProduct != null) {
        context.read<ProductBloc>().add(UpdateProduct(product));
      } else {
        context.read<ProductBloc>().add(AddProduct(product));
      }
    }
  }
}
