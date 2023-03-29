import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:midesk/model/chat/ChatMessage.dart';

enum StateStatus { init, loading, loaded, failure }

class ChatState {
  final List<ChatMessage> chats;
  final String mess;
  final StateStatus status;
  ChatState({
    this.chats = const [],
    this.mess = '',
    this.status = StateStatus.init,
  });
  ChatState copyWith(
      {List<ChatMessage>? chats, String? mess, StateStatus? status}) {
    return ChatState(
      chats: chats ?? this.chats,
      status: status ?? this.status,
      mess: mess ?? this.mess,
    );
  }
}
// abstract class ChatState {}

// class ChatInitial extends ChatState {}

// class ChatLoaded extends ChatState {
//   final List<ChatMessage> chats;
//   ChatLoaded(this.chats);
// }

// class ChatLoading extends ChatState {
//   final List<ChatMessage> oldChat;
//   final bool isFirstFetch;

//   ChatLoading(this.oldChat, {this.isFirstFetch = false});
// }

// class ChatFailure extends ChatState {
//   final List<ChatMessage> chats;
//   ChatFailure(this.chats);
// }
