import 'package:equatable/equatable.dart';
import 'package:midesk/model/chat/ChatMessage.dart';

enum StateStatus { init, loading, loaded, loaded2, failure, searchFailure, noInternet, handleByStatusCode, loadingShadow }

class ChatState extends Equatable {
  final List<ChatMessage> chats;
  final List<ChatMessage> chatsNew;
  final String mess;
  final StateStatus status;
  bool canLoadmore;
  bool firstLChat;
  bool firstInbox;
  bool firstSolved;
  bool firstComment;
  bool isVisibi;
  int page;
  int pageIndex;
  int pageInbox;
  int pageComment;
  int pageLiveChat;
  int pageSolved;
  int index;
  int countNewChat;
  String type;
  int timestamp;
  bool loadPin;
  ChatState({
    this.chatsNew = const [],
    this.chats = const [],
    this.page = 1,
    this.pageIndex = 0,
    this.pageInbox = 1,
    this.pageComment = 1,
    this.pageLiveChat = 1,
    this.pageSolved = 1,
    this.index = 0,
    this.countNewChat = 0,
    this.timestamp = 0,
    this.type = 'inbox',
    this.mess = '',
    this.loadPin = false,
    this.canLoadmore = false,
    this.isVisibi = false,
    this.firstComment = false,
    this.firstSolved = false,
    this.firstLChat = false,
    this.firstInbox = false,
    this.status = StateStatus.init,
  });
  ChatState copyWith(
      {List<ChatMessage>? chats,
      List<ChatMessage>? chatsNew,
      String? type,
      String? mess,
      int? pageIndex,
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
      bool? isVisibi,
      bool? loadPin,
      int? countNewChat,
      bool? firstSolved,
      StateStatus? status,
      bool? canLoadmore}) {
    return ChatState(
      pageIndex: pageIndex ?? this.pageIndex,
      loadPin: loadPin ?? this.loadPin,
      page: page ?? this.page,
      timestamp: timestamp ?? this.timestamp,
      firstComment: firstComment ?? this.firstComment,
      isVisibi: isVisibi ?? this.isVisibi,
      chats: chats ?? this.chats,
      canLoadmore: canLoadmore ?? this.canLoadmore,
      status: status ?? this.status,
      firstLChat: firstLChat ?? this.firstLChat,
      chatsNew: chatsNew ?? this.chatsNew,
      mess: mess ?? this.mess,
      pageLiveChat: pageLiveChat ?? this.pageLiveChat,
      pageSolved: pageSolved ?? this.pageSolved,
      firstInbox: firstInbox ?? this.firstInbox,
      pageInbox: pageInbox ?? this.pageInbox,
      pageComment: pageComment ?? this.pageComment,
      firstSolved: firstSolved ?? this.firstSolved,
      index: index ?? this.index,
      type: type ?? this.type,
      countNewChat: countNewChat ?? this.countNewChat,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        pageIndex,
        chatsNew,
        loadPin,
        chats,
        page,
        pageInbox,
        pageComment,
        pageLiveChat,
        pageSolved,
        index,
        countNewChat,
        timestamp,
        type,
        mess,
        canLoadmore,
        isVisibi,
        firstComment,
        firstSolved,
        firstLChat,
        firstInbox,
        status
      ];
}
