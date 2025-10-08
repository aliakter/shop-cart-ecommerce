import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shop_cart/components/custom_close_button.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class VendorShareCatalogBottomSheet extends StatefulWidget {
  const VendorShareCatalogBottomSheet({super.key});

  @override
  State<VendorShareCatalogBottomSheet> createState() =>
      _VendorShareCatalogBottomSheetState();
}

class _VendorShareCatalogBottomSheetState extends State<VendorShareCatalogBottomSheet> {
  List<String> last7Days() {
    DateTime today = DateTime.now();
    return List.generate(7, (index) {
      DateTime date = today.subtract(Duration(days: index));
      return DateFormat('dd MMM yyyy').format(date);
    });
  }

  List<bool> selectedCatalogs = [];
  String selectedDate = "";

  @override
  void initState() {
    super.initState();
    selectedCatalogs = List.generate(6, (_) => false);
    selectedDate = last7Days()[0];
    _selectAllCatalogs(); // প্রথমে auto select
  }

  bool get allSelected =>
      selectedCatalogs.every((element) => element == true);

  void _selectAllCatalogs() {
    setState(() {
      selectedCatalogs = List.generate(selectedCatalogs.length, (_) => true);
    });
  }

  void _clearAllCatalogs() {
    setState(() {
      selectedCatalogs = List.generate(selectedCatalogs.length, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> dateOptions = last7Days();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.6,
      maxChildSize: 0.90,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Shareable",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        "Catalog",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 4),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey.shade300,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: selectedDate,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                      ),
                      underline: const SizedBox(),
                      onChanged: (value) {
                        setState(() {
                          selectedDate = value!;
                          _selectAllCatalogs();
                        });
                      },
                      items: dateOptions.map<DropdownMenuItem<String>>((date) {
                        return DropdownMenuItem<String>(
                          value: date,
                          child: Text(
                            date,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      if (allSelected) {
                        _clearAllCatalogs();
                      } else {
                        _selectAllCatalogs();
                      }
                    },
                    child: Row(
                      children: [
                        Icon(
                          allSelected
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: Colors.black,
                          size: 26,
                        ),
                        const SizedBox(width: 4),
                        const Text("All", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ],
                    ),
                  ),
                  SizedBox(width: 4),
                  Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () {
                        List<int> selectedIndexes = [];
                        for (int i = 0; i < selectedCatalogs.length; i++) {
                          if (selectedCatalogs[i]) selectedIndexes.add(i);
                        }
                        print("Selected Catalog Indexes: $selectedIndexes");
                      },
                      icon: const Center(
                        child: Icon(Icons.share, size: 15),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const CustomCloseButton(),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(14),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 9,
                  childAspectRatio: 0.60,
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  bool isSelected = selectedCatalogs[index];
                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedCatalogs[index] = !selectedCatalogs[index];
                      });
                    },
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(12)),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.asset(
                                      "assets/images/men.jpg",
                                      fit: BoxFit.cover,
                                    ),
                                    if (isSelected)
                                      Container(
                                        decoration: BoxDecoration(
                                          color:
                                          Colors.black.withOpacity(0.3),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Fabrilife Mens Premium T-shirt",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            PricePattern(
                              priceText: 980.toString(),
                              oldPriceText: "1925",
                              discountText: 60.toString(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Product Id: 232322",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        if (isSelected)
                          const Positioned(
                            top: 8,
                            right: 8,
                            child: Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
