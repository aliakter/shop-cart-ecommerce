import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/blocs/chat_bloc.dart';
import 'package:shop_cart/components/custom_close_button.dart';
import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/add_to_cart/common_cart_for_all_screen.dart';
import 'package:shop_cart/screens/chat/chat_product_details_screen.dart';
import 'package:shop_cart/screens/chat/vendor_share_catalog_bottom_sheet.dart';
import 'package:shop_cart/screens/create_order/create_order_bottom_sheet_screen.dart';
import 'package:shop_cart/screens/create_order/create_order_screen.dart';
import 'package:shop_cart/screens/orders/create_order_from_chat_screen.dart';
import 'package:shop_cart/components/add_product_options_sheet.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:shop_cart/screens/single_category/product_detail_screen.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class ChatDetailScreen extends StatefulWidget {
  final Chat chat;
  final User? currentUsers;

  const ChatDetailScreen({super.key, required this.chat, this.currentUsers});

  @override
  ChatDetailScreenState createState() => ChatDetailScreenState();
}

class ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  Map<int, Color?> selectedColors = {};
  Map<int, String?> selectedSizes = {};
  double height = 310;
  double width = 240;

  @override
  Widget build(BuildContext context) {
    final currentUser =
        context.read<AuthBloc>().state is AuthAuthenticated
            ? (context.read<AuthBloc>().state as AuthAuthenticated).user
            : AuthRepository.getDefaultUser();

    final isVendorView = currentUser.role == UserRole.vendor;
    final isVendorToVendor = isVendorView && widget.chat.type == ChatType.vendorToVendor;
    final authState = context.read<AuthBloc>().state;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: isVendorView ? const Size.fromHeight(113) : const Size.fromHeight(65),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // First Row: Back Icon + Image + Name + "Tap here" + Right Icons
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Back Icon
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.black),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      // Vendor Info
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VendorProfileScreen(
                                storeId: "10",
                                profileType: ProfileType.vendor,
                                isCurrentUser: true,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundImage: widget.chat.vendor.storeProfile != null
                                  ? AssetImage(widget.chat.vendor.storeProfile!)
                                  : null,
                              child: widget.chat.vendor.storeProfile == null
                                  ? Text(
                                widget.chat.vendor.storeName
                                    ?.substring(0, 2)
                                    .toUpperCase() ??
                                    "VN",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${widget.currentUsers!.username}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  "tap here for more info",
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Right Side Icons (Store + Cart)
                      IconButton(
                        icon: const Icon(Icons.store, color: Colors.black),
                        onPressed: () {
                          showCatalogBottomSheet(context);
                        },
                        tooltip: "View Catalogue",
                      ),
                      const SizedBox(width: 4),
                      CommonCartForAllScreen(),
                    ],
                  ),
                  // Second Row: Add Icon + Catalog Icon
                  if(isVendorView)...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.black),
                              onPressed: () {
                                showVendorCreateOrderBottomSheet(context);
                              },
                              tooltip: "Create Order",
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              icon: const Icon(Icons.ios_share_rounded, color: Colors.black),
                              onPressed: () {
                                showVendorShareCatalogBottomSheet(context);
                              },
                              tooltip: "Share Catalog",
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(
                            height: 30,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              onPressed: () {},
                              child: Text(
                                "End Chat",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          final chat = state.chats.firstWhere(
            (c) => c.id == widget.chat.id,
            orElse: () => widget.chat,
          );
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  "assets/images/whatsapp_bg.jpg",
                  fit: BoxFit.cover,
                ),
              ),
              Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: chat.messages.length,
                      itemBuilder: (context, index) {
                        final message = chat.messages[index];
                        // 👇 Check if the message was sent by the current user
                        final isMyMessage = message.senderId == widget.currentUsers!.id;

                        Color bgColor;
                        if (message.content.startsWith('[Order]')) {
                          bgColor = Colors.transparent; // customer product bubble
                        } else if (message.content.startsWith('[Products]')) {
                          bgColor = Colors.transparent; // vendor horizontal list bubble
                        } else if (isMyMessage) {
                          bgColor = const Color(0xFFd9fdd3); // normal right-side message
                        } else {
                          bgColor = Colors.white; // normal left-side message
                        }

                        // 🔹 Dynamic margin and padding logic
                        EdgeInsets margin;
                        EdgeInsets padding;
                        if (message.content.startsWith('[Order]') || message.content.startsWith('[Products]')) {
                          // product-type messages → less padding, more outer spacing
                          margin = const EdgeInsets.symmetric(vertical: 6);
                          padding = EdgeInsets.zero; // inner padding handled by child widget itself
                        } else {
                          // normal text messages → standard bubble spacing
                          margin = const EdgeInsets.symmetric(vertical: 5, horizontal: 0);
                          padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
                        }

                        return Align(
                          alignment: isMyMessage ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: margin,
                            padding: padding,
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _buildMessageContent(message, isMyMessage, index),
                          ),
                        );
                      },
                    ),
                  ),
                  // Message Input with Vendor-to-Vendor Icons
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.black,
                            ),
                            onPressed: () async {
                              final currentUser =
                                  context.read<AuthBloc>().state
                                          is AuthAuthenticated
                                      ? (context.read<AuthBloc>().state
                                              as AuthAuthenticated)
                                          .user
                                      : AuthRepository.getDefaultUser();
                              await showAddProductOptionsSheet(
                                context,
                                onImageSelected: (File? file) {
                                  if (file != null) {
                                    context.read<ChatBloc>().add(
                                      SendMessage(
                                        widget.chat.id,
                                        currentUser.id,
                                        '[Photo] ${file.path.split(Platform.pathSeparator).last}',
                                      ),
                                    );
                                  }
                                },
                                onDocumentSelected: (path, name) {
                                  context.read<ChatBloc>().add(
                                    SendMessage(
                                      widget.chat.id,
                                      currentUser.id,
                                      '[Document] $name',
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: InputDecoration(
                                hintText: "Type a message",
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.black,
                            child: IconButton(
                              icon: Icon(Icons.send, color: Colors.white),
                              onPressed: () {
                                if (_messageController.text.trim().isNotEmpty) {
                                  context.read<ChatBloc>().add(
                                    SendMessage(
                                      widget.chat.id,
                                      currentUser.id,
                                      _messageController.text.trim(),
                                    ),
                                  );
                                  _messageController.clear();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageContent(Message message, bool isMe, int index) {
    final textColor = Colors.black;
    final time = Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        message.timestamp.toString().substring(11, 16),
        style: TextStyle(color: Colors.grey, fontSize: 11),
      ),
    );

    if (message.content.startsWith('[Order]')) {
      return _buildCustomerProduct(index);
    } else if (message.content.startsWith('[Products]')) {
      return _buildVendorProductList();
    } else if (message.content.startsWith('[Photo]')) {
      final url = message.content.substring('[Photo] '.length);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(url, width: 200, height: 200, fit: BoxFit.cover),
          time,
        ],
      );
    } else if (message.content.startsWith('[Document]')) {
      final name = message.content.substring('[Document] '.length);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.picture_as_pdf, color: textColor, size: 50),
          Text(name, style: TextStyle(color: textColor)),
          time,
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(message.content, style: TextStyle(color: textColor)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              time,
              if(isMe == false)...[
                Text("Whatsapp",style: TextStyle(color: Colors.grey, fontSize: 11),),
              ],
              if (isMe) ...[
                Icon(Icons.done_all_rounded, size: 16, color: Colors.grey),
              ],
            ],
          ),
        ],
      );
    }
  }

  Widget _buildOrderSummary(String content, Color textColor, Widget time) {
    try {
      final lines = content.split('\n');
      final orderId = lines[0].substring('[Order] '.length);
      final productBlocks =
          lines
              .sublist(1)
              .join('\n')
              .split('---')
              .where((b) => b.trim().isNotEmpty)
              .toList();

      final products =
          productBlocks.map((block) {
            final pLines = block.trim().split('\n');
            final map = <String, String>{};
            for (var l in pLines) {
              if (l.contains(':')) {
                final parts = l.split(':');
                map[parts[0].trim()] = parts[1].trim();
              }
            }
            return map;
          }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Placed: $orderId',
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),
          ...products.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  if (p['Image'] != null)
                    Image.asset(
                      p['Image']!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['Product'] ?? '',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'x ${p['Quantity'] ?? ''} @ ${p['Price'] ?? ''}',
                          style: TextStyle(color: textColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          time,
        ],
      );
    } catch (e) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(content, style: TextStyle(color: textColor)), time],
      );
    }
  }

  Widget _buildCustomerProduct(int index) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.4),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              showCustomerProductDetailsBottomSheet(context, index);
            },
            child: ClipRRect(
              borderRadius:
              const BorderRadius.all(
                Radius.circular(12),
              ),
              child: Image.asset(
                "assets/images/men.jpg",
                height: height,
                width: width,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8),
                Text(
                  "Fabrilife Mens Premium T-shirt",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                PricePattern(
                  priceText: 520.toString(),
                  oldPriceText: "1925",
                  discountText: 30.toString(),
                ),
                const SizedBox(height: 2),
                Text(
                  "Product Id: 64661615",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                /// 🔹 Add button variants thakle show hobe nahole na unclickable hobe color alada hobe
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.black,
                      padding:
                      const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          30,
                        ),
                      ),
                    ),
                    onPressed: () {
                      showCustomerProductDetailsBottomSheet(context, index);
                    },
                    child: Text(
                      "Add to Bag",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight:
                        FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorProductList() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.49,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 6, // 5 products + 1 for "View All"
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          if (index < 5) {
            // 🔹 Normal product cards
            return Container(
              width: width,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.4),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      showCustomerProductDetailsBottomSheet(context, index);
                    },
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      child: Image.asset(
                        "assets/images/men.jpg",
                        height: height,
                        width: width,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          "Fabrilife Mens Premium T-shirt",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        PricePattern(
                          priceText: 520.toString(),
                          oldPriceText: "1925",
                          discountText: 30.toString(),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Product Id: 64661615",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 40,
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              showCustomerProductDetailsBottomSheet(context, index);
                            },
                            child: const Text(
                              "Add to Bag",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            // 🔹 Last item = View All button
            return Container(
              margin: const EdgeInsets.only(right: 12),
              alignment: Alignment.center,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                ),
                onPressed: () {
                  showCatalogBottomSheet(context);
                },
                label: Row(
                  children: [
                    const Text(
                      "View All",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  List<String> last7Days() {
    DateTime today = DateTime.now();
    return List.generate(7, (index) {
      DateTime date = today.subtract(Duration(days: index));
      return DateFormat('dd MMM yyyy').format(date);
    });
  }

  void showCatalogBottomSheet(BuildContext context) {
    List<String> dateOptions = last7Days();
    String selectedDate = dateOptions[0]; // Default to today

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setInnerState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.9,
              minChildSize: 0.6,
              maxChildSize: 0.90,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              "Catalog",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Dropdown button
                              Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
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
                                    setInnerState(() {
                                      selectedDate = value!;
                                    });
                                  },
                                  items:
                                      dateOptions.map<DropdownMenuItem<String>>(
                                        (date) {
                                          return DropdownMenuItem<String>(
                                            value: date,
                                            child: Text(
                                              date,
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          );
                                        },
                                      ).toList(),
                                ),
                              ),
                              SizedBox(width: 16),
                              CustomCloseButton(),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SizedBox(height: 4),
                    // Product List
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
                          // if (index >= items.length) {
                          //   // Extra loader item
                          //   return const Center(
                          //     child: SizedBox(
                          //       height: 20,
                          //       width: 20,
                          //       child: CircularProgressIndicator(strokeWidth: 2),
                          //     ),
                          //   );
                          // }
                          // final product = items[index];
                          return InkWell(
                            onTap: () {},
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  // flex: 3,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          "assets/images/men.jpg",
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 9,
                                          child: GestureDetector(
                                            onTap: () {},
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.9,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              padding: const EdgeInsets.all(6),
                                              child: Icon(
                                                Icons.favorite_border,
                                                color: Colors.black,
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 16,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                bottomLeft: Radius.circular(8),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.star,
                                                  color: Colors.cyan,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  '${3.2} | ${4}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 8),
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
                              ],
                            ),
                          );
                        },
                      ),
                      // GridView.builder(
                      //   padding: const EdgeInsets.all(10),
                      //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //     crossAxisCount: 2,
                      //     crossAxisSpacing: 14,
                      //     mainAxisSpacing: 14,
                      //     childAspectRatio: 0.60,
                      //   ),
                      //   controller: scrollController,
                      //   itemCount: 6,
                      //   itemBuilder: (context, index) {
                      //     final List<Color> demoColors = [Colors.red, Colors.green, Colors.blue];
                      //     final Map<Color, List<String>> sizeOptions = {
                      //       Colors.red: ['S', 'M', 'L'],
                      //       Colors.green: ['M', 'L', 'XL'],
                      //       Colors.blue: ['S', 'L'],
                      //     };
                      //
                      //     Color? selectedColor = selectedColors[index];
                      //     String? selectedSize = selectedSizes[index];
                      //
                      //     return Container(
                      //       decoration: BoxDecoration(
                      //         color: Colors.grey.shade100,
                      //         borderRadius: BorderRadius.circular(12),
                      //       ),
                      //       child: Column(
                      //         children: [
                      //           // Product Image
                      //           ClipRRect(
                      //             borderRadius: BorderRadius.circular(12),
                      //             child: Image.asset(
                      //               'assets/images/men.jpg',
                      //               height: 140,
                      //               width: double.infinity,
                      //               fit: BoxFit.cover,
                      //             ),
                      //           ),
                      //           const SizedBox(height: 8),
                      //           // Product Info
                      //           Padding(
                      //             padding: const EdgeInsets.only(left: 8, right: 8),
                      //             child: Column(
                      //               crossAxisAlignment: CrossAxisAlignment.start,
                      //               children: [
                      //                 Text(
                      //                   "Fabrilife Mens Premium T-shirt",
                      //                   maxLines: 2,
                      //                   overflow: TextOverflow.ellipsis,
                      //                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      //                 ),
                      //                 SizedBox(height: 4),
                      //                 // Price with discount
                      //                 Row(
                      //                   children: [
                      //                     Text(
                      //                       "₹800.00", // discounted price
                      //                       style: TextStyle(
                      //                         fontWeight: FontWeight.w600,
                      //                         fontSize: 14,
                      //                       ),
                      //                     ),
                      //                     SizedBox(width: 6),
                      //                     Text(
                      //                       "₹980.00", // original price
                      //                       style: TextStyle(
                      //                         fontSize: 14,
                      //                         color: Colors.grey,
                      //                         decoration: TextDecoration.lineThrough,
                      //                       ),
                      //                     ),
                      //                     SizedBox(width: 6),
                      //                     Text(
                      //                       "70% OFF", // original price
                      //                       style: TextStyle(color: Colors.green),
                      //                     ),
                      //                   ],
                      //                 ),
                      //                 SizedBox(height: 4),
                      //                 Text("Product Id: 232322"),
                      //                 SizedBox(height: 6),
                      //                 // 🔹 Color Row
                      //                 // Row(
                      //                 //   children: [
                      //                 //     const Text("Color:", style: TextStyle(fontWeight: FontWeight.w600)),
                      //                 //     const SizedBox(width: 8),
                      //                 //     Wrap(
                      //                 //       spacing: 6,
                      //                 //       children: demoColors.map((color) {
                      //                 //         bool isSelected = selectedColor == color;
                      //                 //         return GestureDetector(
                      //                 //           onTap: () {
                      //                 //             setInnerState(() {
                      //                 //               selectedColors[index] = color;
                      //                 //               selectedSizes[index] = null;
                      //                 //             });
                      //                 //           },
                      //                 //           child: Container(
                      //                 //             width: 22,
                      //                 //             height: 22,
                      //                 //             decoration: BoxDecoration(
                      //                 //               color: color,
                      //                 //               shape: BoxShape.circle,
                      //                 //               border: Border.all(
                      //                 //                 color: isSelected ? Colors.blue : Colors.grey.shade300,
                      //                 //                 width: 1,
                      //                 //               ),
                      //                 //             ),
                      //                 //           ),
                      //                 //         );
                      //                 //       }).toList(),
                      //                 //     ),
                      //                 //   ],
                      //                 // ),
                      //                 // 🔹 Size Row (only shows if color selected)
                      //                 // if (selectedColor != null) ...[
                      //                 //   const SizedBox(height: 10),
                      //                 //   Row(
                      //                 //     crossAxisAlignment: CrossAxisAlignment.start,
                      //                 //     children: [
                      //                 //       const Text("Size:", style: TextStyle(fontWeight: FontWeight.w600)),
                      //                 //       const SizedBox(width: 8),
                      //                 //       Wrap(
                      //                 //         spacing: 6,
                      //                 //         children: sizeOptions[selectedColor]!.map((size) {
                      //                 //           bool isSelected = selectedSize == size;
                      //                 //           return GestureDetector(
                      //                 //             onTap: () {
                      //                 //               setInnerState(() {
                      //                 //                 selectedSizes[index] = size;
                      //                 //               });
                      //                 //             },
                      //                 //             child: Container(
                      //                 //               width: 22,
                      //                 //               height: 22,
                      //                 //               padding: EdgeInsets.all(2),
                      //                 //               decoration: BoxDecoration(
                      //                 //                 // color: color,
                      //                 //                 shape: BoxShape.circle,
                      //                 //                 border: Border.all(
                      //                 //                   color: isSelected ? Colors.blue : Colors.grey.shade300,
                      //                 //                   width: 1,
                      //                 //                 ),
                      //                 //               ),
                      //                 //               child: Center(child: Text(size)),
                      //                 //             ),
                      //                 //           );
                      //                 //         }).toList(),
                      //                 //       ),
                      //                 //     ],
                      //                 //   ),
                      //                 // ],
                      //                 // SizedBox(height: 4),
                      //                 BlocBuilder<ChatDetailsBloc, QuantityState>(
                      //                   builder: (context, state) {
                      //                     final qty = state.quantities[index] ?? 1;
                      //                     return Row(
                      //                       mainAxisSize: MainAxisSize.min,
                      //                       children: [
                      //                         // Minus Button
                      //                         InkWell(
                      //                           onTap: () {
                      //                             context.read<ChatDetailsBloc>().add(DecrementQuantity(index));
                      //                           },
                      //                           child: Container(
                      //                             padding: const EdgeInsets.all(2),
                      //                             decoration: BoxDecoration(
                      //                               border: Border.all(color: Colors.grey),
                      //                               borderRadius: BorderRadius.circular(6),
                      //                             ),
                      //                             child: const Icon(Icons.remove, size: 18),
                      //                           ),
                      //                         ),
                      //                         const SizedBox(width: 6),
                      //                         // Quantity Text
                      //                         Container(
                      //                           padding: const EdgeInsets.only(left: 7, right: 7, top: 2, bottom: 2),
                      //                           decoration: BoxDecoration(
                      //                             border: Border.all(color: Colors.grey),
                      //                             borderRadius: BorderRadius.circular(6),
                      //                           ),
                      //                           child: Text(
                      //                             "$qty",
                      //                             style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      //                           ),
                      //                         ),
                      //                         const SizedBox(width: 6),
                      //                         // Plus Button
                      //                         InkWell(
                      //                           onTap: () {
                      //                             context.read<ChatDetailsBloc>().add(IncrementQuantity(index));
                      //                           },
                      //                           child: Container(
                      //                             padding: const EdgeInsets.all(2),
                      //                             decoration: BoxDecoration(
                      //                               border: Border.all(color: Colors.grey),
                      //                               borderRadius: BorderRadius.circular(6),
                      //                             ),
                      //                             child: const Icon(Icons.add, size: 18),
                      //                           ),
                      //                         ),
                      //                       ],
                      //                     );
                      //                   },
                      //                 ),
                      //                 const SizedBox(height: 14),
                      //                 SizedBox(
                      //                   height: 30,
                      //                   width: double.infinity,
                      //                   child: ElevatedButton(
                      //                     style: ElevatedButton.styleFrom(
                      //                       backgroundColor: Colors.black,
                      //                       padding: const EdgeInsets.symmetric(vertical: 0),
                      //                       shape: RoundedRectangleBorder(
                      //                         borderRadius: BorderRadius.circular(30),
                      //                       ),
                      //                     ),
                      //                     onPressed: () {},
                      //                     child: const Text(
                      //                       "Add to Bag",
                      //                       style: TextStyle(fontSize: 16, color: Colors.white),
                      //                     ),
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     );
                      //   },
                      // ),
                    ),
                    SizedBox(height: 8),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void showCustomerProductDetailsBottomSheet(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return ChatProductDetailsScreen(index: index);
      },
    );
  }

  void showVendorCreateOrderBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return CreateOrderBottomSheetScreen();
      },
    );
  }

  void showVendorShareCatalogBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return VendorShareCatalogBottomSheet();
      },
    );
  }
}
