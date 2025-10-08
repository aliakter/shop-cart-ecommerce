import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/components/custom_dropdown_button_screen.dart';
import 'package:shop_cart/screens/add_product/add_product_screen.dart';

class Product {
  final String id;
  final String name;
  final String sku;
  final String category;
  final double mrp;
  final double price;
  final int stock;
  final String status;
  final String visible;
  bool visibleValue;
  final DateTime createdAt;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.mrp,
    required this.price,
    required this.stock,
    required this.status,
    required this.visible,
    required this.visibleValue,
    required this.createdAt,
    required this.imageUrl,
  });

  String get stockStatus => stock <= 10 ? "Low" : "In Stock";
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedBulkActions;
  final Set<String> selectedProducts = {};
  final bool chooseSelectedValue = false;
  String? selectedFilter;

  // Filter states
  Map<String, bool> filterOptions = {
    'Online': false,
    'Draft': false,
    'Visible': false,
    'Hidden': false,
    'In Stock': false,
    'Out of Stock': false,
  };

  final List<String> tabs = [
    'All',
    'Beauty',
    'Footwear',
    'Jewellery',
    'Sarees',
    'T-shirts',
  ];

  // 👉 Demo data
  List<Product> productList = [
    Product(
      id: 'P001',
      name: 'Saree 501',
      sku: 'BHDFDHF',
      category: 'T-shirts', // Seems like mistake in screenshot?
      mrp: 2000,
      price: 599,
      stock: 10,
      status: 'Draft',
      visible: "Visible",
      visibleValue: true,
      createdAt: DateTime(2025, 9, 27, 11, 0, 42),
      imageUrl: 'Tracker-vs-Smartwatch.png',
    ),
    Product(
      id: 'P002',
      name: 'Silk Saree 101',
      sku: 'LKJ123',
      category: 'Sarees',
      mrp: 3000,
      price: 4000,
      stock: 100,
      status: 'Draft',
      visible: "Hidden",
      visibleValue: false,
      createdAt: DateTime(2025, 9, 26, 18, 35, 48),
      imageUrl: 'Tracker-vs-Smartwatch.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Apply filters to orders
  List<Product> _applyFilters(List<Product> products) {
    return products.where((order) {
      bool matches = true;

      if (filterOptions['Draft'] == true) {
        matches &= order.status == 'Draft';
      }
      if (filterOptions['Online'] == true) {
        matches &= order.status == 'Delivered'; // Example mapping
      }
      if (filterOptions['Visible'] == true) {
        matches &= order.status == 'Shipped'; // Example mapping
      }
      if (filterOptions['Hidden'] == true) {
        matches &= order.status == 'Pending'; // Example mapping
      }
      if (filterOptions['In Stock'] == true) {
        // matches &= order.total > 50; // Example condition
      }
      if (filterOptions['Out of Stock'] == true) {
        // matches &= order.total < 50; // Example condition
      }

      return matches;
    }).toList();
  }

  List<Product> _getCategoryForTab(String tab) {
    List<Product> filteredList = productList;

    // Example: you can filter based on tab name if needed
    // (You may want to add category field to Order class for exact match)

    filteredList = _applyFilters(filteredList);

    return filteredList;
  }

  int _getCountForTab(String tab) {
    return _getCategoryForTab(tab).length;
  }

  void _handleBulkAction(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "$action generated for ${selectedProducts.length} order(s)!",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    setState(() {
      selectedProducts.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text("Inventory", style: TextStyle(fontWeight: FontWeight.w500)),
          actions: [
            SizedBox(
              height: 36,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.push(
                    context, MaterialPageRoute(
                      builder: (context) => AddProductScreen()),
                  );
                },
                child: Text(
                  'Create a product',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
          ],
          bottom: TabBar(
            isScrollable: true,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.symmetric(horizontal: 16),
            labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            tabs: tabs.map((tab) {
              return Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tab),
                    const SizedBox(width: 4),
                    Text(
                      "(${_getCountForTab(tab)})",
                      style: const TextStyle(color: Colors.black, fontSize: 13),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (selectedProducts.isNotEmpty)
                    SizedBox(
                      height: 44,
                      width: 135,
                      child: CustomDropdown(
                        value: _selectedBulkActions,
                        hint: 'Bulk Actions',
                        items: ['Delete Products', 'Publish Products', 'Move to Draft', 'Toggle Visibility'],
                        onChanged: (val) {
                          if (val != null) _handleBulkAction(val);
                        },
                      ),
                    ),
                  if (selectedProducts.isNotEmpty) const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.4),
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search, color: Colors.grey),
                          border: InputBorder.none,
                          hintText: "Search Items",
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.4),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune, size: 20),
                      onPressed: _showFilterBottomSheet,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: tabs.map((tab) {
                  final tabOrders = _getCategoryForTab(tab);
                  if (tabOrders.isEmpty) {
                    return const Center(child: Text("No Data Found"));
                  }
                  return ListView.builder(
                    itemCount: tabOrders.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(tabOrders[index]);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Product product) {
    final String formattedDate = DateFormat('yyyy-MM-dd').format(product.createdAt);
    final String formattedTime = DateFormat('hh:mm a').format(product.createdAt);
    final bool isSelected = selectedProducts.contains(product.id);

    return GestureDetector(
      onLongPress: () {
        setState(() {
          isSelected
              ? selectedProducts.remove(product.id)
              : selectedProducts.add(product.id);
        });
      },
      onTap: () {
        Navigator.push(
          context, MaterialPageRoute(
            builder: (context) => AddProductScreen()),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isSelected ? Colors.grey.withOpacity(0.3) : Colors.grey.withOpacity(0.6),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
          border: isSelected ? Border.all(color: Colors.grey, width: 1) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  "assets/images/${product.imageUrl}",
                  height: 123,
                  width: 110,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                          ),
                        ),
                        FlutterSwitch(
                          width: 36.0,
                          height: 20.0,
                          toggleSize: 15.0,
                          value: product.visibleValue,
                          activeColor: Colors.blue.shade900,
                          inactiveColor: Colors.grey.shade400,
                          onToggle: (val) {
                            setState(() {
                              product.visibleValue = val;
                            });
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                          "2491039",
                          style: const TextStyle(
                            fontSize: 16,
                          ),
                        ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              "₹${product.mrp.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontSize: 16,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            SizedBox(width: 6),
                            Text(
                              "₹${product.price.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: Icon(
                            Icons.delete_forever_rounded,
                            color: Colors.red,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Stock: ${product.stock.toString()}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: EdgeInsets.only(left: 5, right: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.greenAccent,
                              ),
                              child: Text(
                                product.visible,
                                style: const TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Container(
                              padding: EdgeInsets.only(left: 5, right: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.orange.shade200,
                              ),
                              child: Text(
                                product.status,
                                style: const TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.only(left: 5, right: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.grey,
                          ),
                          child: Text(
                            product.category,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formattedTime),
                            SizedBox(width: 6),
                            Text(formattedDate),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final List<String> filterOptions2 = [
    'Online',
    'Draft',
    'Visible',
    'Hidden',
    'In Stock',
    'Out of Stock',
  ];

  // Show filter bottom sheet
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Filter Options", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  // 👇 Filter List
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: filterOptions2.length,
                    itemBuilder: (context, index) {
                      String option = filterOptions2[index];
                      return ListTile(
                        title: Text(option),
                        trailing: selectedFilter == option
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : const Icon(Icons.circle_outlined, color: Colors.grey),
                        onTap: () {
                          setModalState(() {
                            selectedFilter = option;
                          });
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        // 🔄 apply selectedFilter to actual product filter logic here
                      });
                    },
                    child: const Text("Apply"),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

