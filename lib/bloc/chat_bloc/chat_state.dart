import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:midesk/model/chat/ChatMessage.dart';

enum StateStatus { init, loading, loaded, failure, searchFailure }

class ChatState {
  final List<ChatMessage> chats;
  final String mess;
  final StateStatus status;
  bool canLoadmore;
  int page;
  ChatState({
    this.chats = const [],
    this.page = 1,
    this.mess = '',
    this.canLoadmore = false,
    this.status = StateStatus.init,
  });
  ChatState copyWith(
      {List<ChatMessage>? chats,
      String? mess,
      int? page,
      StateStatus? status,
      bool? canLoadmore}) {
    return ChatState(
      page: page ?? this.page,
      chats: chats ?? this.chats,
      canLoadmore: canLoadmore ?? this.canLoadmore,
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
