import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/models/chat.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/repositories/chat_repository.dart';

abstract class ChatEvent {}

class LoadChats extends ChatEvent {
  final String userId;
  LoadChats(this.userId);
}

class StartChat extends ChatEvent {
  final String customerId;
  final String vendorId;
  StartChat(this.customerId, this.vendorId);
}

class SendMessage extends ChatEvent {
  final String chatId;
  final String senderId;
  final String content;
  SendMessage(this.chatId, this.senderId, this.content);
}

class ChatState {
  final List<Chat> chats;
  final bool isLoading;
  final String? error;

  ChatState({
    this.chats = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<Chat>? chats,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      chats: chats ?? this.chats,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository chatRepository;

  ChatBloc(this.chatRepository) : super(ChatState()) {
    on<LoadChats>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      try {
        final chats = chatRepository.getChats(event.userId);
        emit(state.copyWith(chats: chats, isLoading: false));
      } catch (e) {
        emit(state.copyWith(isLoading: false, error: e.toString()));
      }
    });

    on<StartChat>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      try {
        final chat = await chatRepository.startChat(event.customerId, event.vendorId);
        final updatedChats = [...state.chats, chat];
        emit(state.copyWith(chats: updatedChats, isLoading: false));
      } catch (e) {
        emit(state.copyWith(isLoading: false, error: e.toString()));
      }
    });

    on<SendMessage>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      try {
        final updatedChat = await chatRepository.sendMessage(
          event.chatId,
          event.senderId,
          event.content,
        );
        final updatedChats = state.chats.map((chat) {
          return chat.id == event.chatId ? updatedChat : chat;
        }).toList();
        emit(state.copyWith(chats: updatedChats, isLoading: false));
      } catch (e) {
        emit(state.copyWith(isLoading: false, error: e.toString()));
      }
    });
  }
}