import 'package:equatable/equatable.dart';
import 'package:midesk/model/chat/ChatMessage.dart';

import '../../model/chat/paramsChat.dart';
import '../../screen/chat/chat_screen.dart';

enum StateStatus { init, loading, loaded, failure, searchFailure, noInternet, handleByStatusCode, loadingShadow }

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
  bool enableFilter;
  DynamicFilterChat? dynamicFilter;
  List<ParentFilter> rowDialogFilter;
  String dateUpdate;
  ChatState(
      {this.chatsNew = const [],
      this.chats = const [],
      this.rowDialogFilter = const [],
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
      this.dateUpdate = '',
      this.mess = '',
      this.enableFilter = false,
      this.loadPin = false,
      this.canLoadmore = false,
      this.isVisibi = false,
      this.firstComment = false,
      this.firstSolved = false,
      this.firstLChat = false,
      this.firstInbox = false,
      this.status = StateStatus.init,
      this.dynamicFilter});
  ChatState copyWith(
      {List<ChatMessage>? chats,
      List<ChatMessage>? chatsNew,
      List<ParentFilter>? rowDialogFilter,
      DynamicFilterChat? dynamicFilter,
      String? type,
      String? dateUpdate,
      String? mess,
      int? pageIndex,
      int? page,
      int? index,
      int? pageInbox,
      int? pageComment,
      int? pageLiveChat,
      int? pageSolved,
      int? timestamp,
      bool? enableFilter,
      bool? firstLChat,
      bool? firstComment,
      bool? firstInbox,
      bool? isVisibi,
      bool? loadPin,
      int? countNewChat,
      bool? firstSolved,
      StateStatus? status,
      bool? canLoadmore}) {
    print('dynamicFilter ${this.dynamicFilter} ');
    return ChatState(
      dateUpdate: dateUpdate ?? this.dateUpdate,
      enableFilter: enableFilter ?? this.enableFilter,
      rowDialogFilter: rowDialogFilter ?? this.rowDialogFilter,
      pageIndex: pageIndex ?? this.pageIndex,
      loadPin: loadPin ?? this.loadPin,
      page: page ?? this.page,
      dynamicFilter: dynamicFilter,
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
        rowDialogFilter,
        dateUpdate,
        dynamicFilter,
        enableFilter,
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
