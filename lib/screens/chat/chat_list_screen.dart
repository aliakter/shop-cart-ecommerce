import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_state.dart';
import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/screens/chat/chat_detail_screen.dart';
import 'package:shop_cart/screens/dashboard/dashboard_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final demoCustomer = User(id: 'customer_456', username: 'Croma Fashion');
  final demoVendor = User(id: 'vendor_123', username: 'Abid Rahman');
  late List<Chat> demoChats;

  // 🔹 Date range variables
  DateTimeRange? selectedDateRange;
  final TextEditingController dateRangeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    demoChats = [
      Chat(
        id: 'chat_001',
        type: ChatType.customerToVendor,
        vendor: demoCustomer,
        messages: [
          Message(
            id: 'msg_001',
            senderId: 'vendor_123',
            content: 'Welcome to our store!',
            timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
          ),
          Message(
            id: 'msg_002',
            senderId: 'customer_456',
            content: 'Can I see more colors of this item?',
            timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      Chat(
        id: 'chat_002',
        type: ChatType.customerToVendor,
        vendor: demoCustomer,
        messages: [
          Message(
            id: 'msg_001',
            senderId: 'vendor_789',
            content: 'New arrivals are in stock!',
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
        lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  @override
  void dispose() {
    dateRangeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState is AuthAuthenticated
            ? authState.user
            : AuthRepository.getDefaultUser();
        final isVendor = user.role == UserRole.vendor;
        final isCustomer = user.role == UserRole.customer;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: IconButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => DashboardScreen()),
                              );
                            },
                            icon: Icon(Icons.arrow_back_rounded, color: Colors.black),
                          ),
                        ),
                        Expanded(
                          flex: 10,
                          child: TabBar(
                            dividerColor: Colors.transparent,
                            unselectedLabelColor: Colors.black,
                            tabs: [
                              Tab(text: "All (${demoChats.length})"),
                              Tab(text: "Active (${demoChats.where((c) => c.messages.isNotEmpty).length})"),
                              Tab(text: "Closed (${demoChats.where((c) => c.messages.isEmpty).length})"),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: SizedBox(
                        height: 40,
                        width: dateRangeController.text.isNotEmpty ? 153 : 45,
                        child: GestureDetector(
                          onTap: () async {
                            final DateTimeRange? picked = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                              // 🔹 Theme customize
                              builder: (BuildContext context, Widget? child) {
                                return AnnotatedRegion<SystemUiOverlayStyle>(
                                  value: const SystemUiOverlayStyle(
                                    statusBarColor: Colors.black,
                                    statusBarIconBrightness: Brightness.light,
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      scaffoldBackgroundColor: Colors.white,
                                      colorScheme: ColorScheme.light(
                                        primary: Colors.black,
                                        onPrimary: Colors.white,
                                        surface: Colors.white,
                                        onSurface: Colors.black,
                                      ),
                                      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Colors.pink),
                                      ),
                                    ),
                                    child: child!,
                                  ),
                                );
                              },
                            );

                            if (picked != null) {
                              setState(() {
                                selectedDateRange = picked;
                                dateRangeController.text =
                                "${picked.start.day}/${picked.start.month}/${picked.start.year} - ${picked.end.day}/${picked.end.month}/${picked.end.year}";
                              });
                            }
                          },
                          child: AbsorbPointer(
                            child: TextField(
                              controller: dateRangeController,
                              style: const TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
                                prefixIcon: dateRangeController.text.isEmpty ? Icon(Icons.date_range_rounded) : null,
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // 🔹 Search Bar
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Search",
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.all(0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // 🔹 Chat List
                    Expanded(
                      child: TabBarView(
                        children: [
                          // All Chats
                          buildChatList(isVendor, isCustomer, authState, demoChats),
                          // Active Chats
                          buildChatList(isVendor, isCustomer, authState,
                              demoChats.where((c) => c.messages.isNotEmpty).toList()),
                          // Closed Chats
                          buildChatList(isVendor, isCustomer, authState,
                              demoChats.where((c) => c.messages.isEmpty).toList()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  bool isActive(Chat chat) {
    // ✅ Example: last message 1 hour er modhhe hoile active
    if (chat.messages.isEmpty) return false;
    final last = chat.messages.last.timestamp;
    return DateTime.now().difference(last) < const Duration(hours: 1);
  }

  Widget buildChatList(bool isVendor, bool isCustomer, AuthState authState, List<Chat> chats) {
    return ListView.builder(
      itemCount: demoChats.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final chat = demoChats[index];
        final lastMessage = chat.messages.isNotEmpty
            ? chat.messages.last.content
            : "No messages";
        final profileUser = isCustomer ? demoCustomer : demoVendor;
        final userName = profileUser.username ?? "User";
        final userInitials = userName.isNotEmpty ? userName.substring(0, 2).toUpperCase() : "U";

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Stack(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: profileUser.storeProfile != null
                    ? AssetImage(profileUser.storeProfile!)
                    : null,
                backgroundColor: Colors.blueAccent,
                child: profileUser.storeProfile == null
                    ? Text(userInitials, style: const TextStyle(color: Colors.white))
                    : null,
              ),
              // 🔹 Status circle
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  height: 14,
                  width: 14,
                  decoration: BoxDecoration(
                    color: isActive(chat) ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2), // white border
                  ),
                ),
              ),
            ],
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Text(
                chat.lastUpdated.toString().substring(0, 10).replaceAll("-", "/"),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          subtitle: Row(
            children: [
              const Icon(Icons.done_all_rounded, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ],
          ),
          onTap: () {
            final currentUser = authState is AuthAuthenticated
                ? (isVendor ? demoVendor : demoCustomer)
                : demoCustomer;

            final demoChat = Chat(
              id: 'chat_001',
              type: ChatType.customerToVendor,
              vendor: demoVendor,
              messages: [
                Message(
                  id: 'msg_001',
                  senderId: 'vendor_123',
                  content: 'Welcome to our store!',
                  timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
                ),
                Message(
                  id: 'msg_002',
                  senderId: 'customer_456',
                  content: 'I am interested in your products.',
                  timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
                ),
                Message(
                  id: 'msg_003',
                  senderId: 'customer_456',
                  content: '[Order] Product with color + size',
                  timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
                ),
                Message(
                  id: 'msg_004',
                  senderId: 'vendor_123',
                  content: '[Products] Vendor product list',
                  timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
                ),
              ],
              lastUpdated: DateTime.now(),
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailScreen(
                  chat: demoChat,
                  currentUsers: currentUser,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
