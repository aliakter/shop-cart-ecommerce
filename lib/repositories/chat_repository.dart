import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/auth_repository.dart';

class ChatRepository {
  final List<Chat> _chats = [];

  ChatRepository() {
    _initMockChats();
  }

  List<Chat> getChats(String userId) {
    // Return chats where the user is either the customer or a participant in messages
    return _chats.where((chat) {
      return chat.messages.any((msg) => msg.senderId == userId) ||
          chat.type == ChatType.customerToVendor;
    }).toList();
  }

  Chat? getChat(String chatId) {
    try {
      return _chats.firstWhere((chat) => chat.id == chatId);
    } catch (e) {
      return null;
    }
  }

  Future<Chat> startChat(String customerId, String vendorId) async {
    final vendor = AuthRepository.getDefaultUsers().firstWhere(
      (user) => user.id == vendorId,
      orElse: () => AuthRepository.getDefaultUser(),
    );

    final existingChat = _chats.firstWhere(
      (chat) => chat.vendor.id == vendorId && chat.type == ChatType.customerToVendor,
      orElse: () => Chat(
        id: 'CHAT-${DateTime.now().millisecondsSinceEpoch}',
        type: ChatType.customerToVendor,
        vendor: vendor,
        messages: [
          Message(
            id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
            senderId: customerId,
            content: "Interested in your products!",
            timestamp: DateTime.now(),
          ),
        ],
        lastUpdated: DateTime.now(),
      ),
    );

    if (!_chats.contains(existingChat)) {
      _chats.add(existingChat);
    }

    return existingChat;
  }

  Future<Chat> sendMessage(String chatId, String senderId, String content) async {
    final chat = getChat(chatId);
    if (chat == null) throw Exception('Chat not found');

    final newMessage = Message(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      senderId: senderId,
      content: content,
      timestamp: DateTime.now(),
    );

    final updatedChat = chat.copyWith(
      messages: [...chat.messages, newMessage],
      lastUpdated: DateTime.now(),
    );

    final index = _chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      _chats[index] = updatedChat;
    } else {
      _chats.add(updatedChat);
    }

    return updatedChat;
  }

  void _initMockChats() {
    // Empty for now; chats created dynamically
  }
}