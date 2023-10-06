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
  bool firstInbox;
  bool firstSolved;
  bool firstComment;
  int page;
  int pageInbox;
  int pageComment;
  int pageLiveChat;
  int pageSolved;
  int index;
  String type;
  int timestamp;
  ChatState({
    this.chats = const [],
    this.page = 1,
    this.pageInbox = 1,
    this.pageComment = 1,
    this.pageLiveChat = 1,
    this.pageSolved = 1,
    this.index = 0,
    this.timestamp = 0,
    this.type = 'inbox',
    this.mess = '',
    this.canLoadmore = false,
    this.firstComment = false,
    this.firstSolved = false,
    this.firstLChat = false,
    this.firstInbox = false,
    this.status = StateStatus.init,
  });
  ChatState copyWith(
      {List<ChatMessage>? chats,
      String? type,
      String? mess,
      int? page,
      int? index,
      int? pageInbox,
      int? pageComment,
      int? pageLiveChat,
      int? pageSolved,
      int? timestamp,
      bool? firstLChat,
      bool? firstComment,
      bool? firstInbox,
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
      pageLiveChat: pageLiveChat ?? this.pageLiveChat,
      pageSolved: pageSolved ?? this.pageSolved,
      firstInbox: firstInbox ?? this.firstInbox,
      pageInbox: pageInbox ?? this.pageInbox,
      pageComment: pageComment ?? this.pageComment,
      firstSolved: firstSolved ?? this.firstSolved,
      index: index ?? this.index,
      type: type ?? this.type,
    );
  }
}
