import 'package:shop_cart/models/user.dart';

enum ChatType { customerToVendor, customerSupport,vendorToVendor }

class Chat {
  final String id;
  final ChatType type;
  final User vendor; // The vendor this chat is with
  final List<Message> messages;
  final DateTime lastUpdated;

  Chat({
    required this.id,
    required this.type,
    required this.vendor,
    this.messages = const [],
    required this.lastUpdated,
  });

  Chat copyWith({
    String? id,
    ChatType? type,
    User? vendor,
    List<Message>? messages,
    DateTime? lastUpdated,
  }) {
    return Chat(
      id: id ?? this.id,
      type: type ?? this.type,
      vendor: vendor ?? this.vendor,
      messages: messages ?? this.messages,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class Message {
  final String id;
  final String senderId; // User ID (customer or vendor)
  final String content;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });

  Message copyWith({
    String? id,
    String? senderId,
    String? content,
    DateTime? timestamp,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}