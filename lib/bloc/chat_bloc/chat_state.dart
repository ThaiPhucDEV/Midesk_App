import 'package:midesk/model/chat/ChatMessage.dart';

enum StateStatus {
  init,
  loading,
  loaded,
  failure,
  searchFailure,
  loadingShadow
}

class ChatState {
  final List<ChatMessage> chats;
  final String mess;
  final StateStatus status;
  bool canLoadmore;
  bool firstLChat;
  bool firstSolved;
  bool firstComment;
  int page;
  int index;
  String type;
  int timestamp;
  ChatState({
    this.chats = const [],
    this.page = 1,
    this.index = 0,
    this.timestamp = 0,
    this.type = 'inbox',
    this.mess = '',
    this.canLoadmore = false,
    this.firstComment = false,
    this.firstSolved = false,
    this.firstLChat = false,
    this.status = StateStatus.init,
  });
  ChatState copyWith(
      {List<ChatMessage>? chats,
      String? type,
      String? mess,
      int? page,
      int? index,
      int? timestamp,
      bool? firstLChat,
      bool? firstComment,
      bool? firstSolved,
      StateStatus? status,
      bool? canLoadmore}) {
    return ChatState(
      page: page ?? this.page,
      timestamp: timestamp ?? this.timestamp,
      firstComment: firstComment ?? this.firstComment,
      chats: chats ?? this.chats,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      status: status ?? this.status,
      firstLChat: firstLChat ?? this.firstLChat,
      mess: mess ?? this.mess,
      firstSolved: firstSolved ?? this.firstSolved,
      index: index ?? this.index,
      type: type ?? this.type,
    );
  }
}
