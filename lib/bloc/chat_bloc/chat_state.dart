import 'package:equatable/equatable.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import '../../model/chat/paramsChat.dart';
import 'chat_cubit.dart';

enum StateStatus {
  init,
  loading,
  loaded,
  failure,
  searchFailure,
  noInternet,
  handleByStatusCode,
  loadingShadow,
}

class ChatState extends Equatable {
  bool alertFilter;
  final List<ChatMessage> chats;
  final List<ChatMessage> chatsNew;
  final String mess;
  PageChat pageChat;
  final StateStatus status;
  bool canLoadmore;
  bool firstLChat;
  bool firstZaloChat;
  bool firstInbox;
  bool firstSolved;
  bool firstComment;
  bool isVisibi;
  int page;
  int pageInbox;
  int pageComment;
  int pageLiveChat;
  int pageSolved;
  int indexFacebook;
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
      this.pageChat = PageChat.allChat,
      this.chats = const [],
      this.rowDialogFilter = const [],
      this.page = 1,
      this.pageInbox = 1,
      this.pageComment = 1,
      this.pageLiveChat = 1,
      this.pageSolved = 1,
      this.indexFacebook = 0,
      this.countNewChat = 0,
      this.timestamp = 0,
      this.type = 'inbox',
      this.dateUpdate = '',
      this.mess = '',
      this.alertFilter = false,
      this.enableFilter = false,
      this.loadPin = false,
      this.canLoadmore = false,
      this.isVisibi = false,
      this.firstComment = false,
      this.firstSolved = false,
      this.firstLChat = false,
      this.firstInbox = false,
      this.firstZaloChat = false,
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
      PageChat? pageChat,
      int? indexFacebook,
      int? pageInbox,
      int? pageComment,
      int? pageLiveChat,
      int? pageSolved,
      int? timestamp,
      bool? alertFilter,
      bool? enableFilter,
      bool? firstLChat,
      bool? firstComment,
      bool? firstInbox,
      bool? firstZaloChat,
      bool? isVisibi,
      bool? loadPin,
      int? countNewChat,
      bool? firstSolved,
      StateStatus? status,
      bool? canLoadmore}) {
    print('dynamicFilter ${this.dynamicFilter} ');
    return ChatState(
      alertFilter: alertFilter ?? this.alertFilter,
      pageChat: pageChat ?? this.pageChat,
      dateUpdate: dateUpdate ?? this.dateUpdate,
      enableFilter: enableFilter ?? this.enableFilter,
      rowDialogFilter: rowDialogFilter ?? this.rowDialogFilter,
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
      firstZaloChat: firstZaloChat ?? this.firstZaloChat,
      firstInbox: firstInbox ?? this.firstInbox,
      pageInbox: pageInbox ?? this.pageInbox,
      pageComment: pageComment ?? this.pageComment,
      firstSolved: firstSolved ?? this.firstSolved,
      indexFacebook: indexFacebook ?? this.indexFacebook,
      type: type ?? this.type,
      countNewChat: countNewChat ?? this.countNewChat,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        alertFilter,
        pageChat,
        firstZaloChat,
        rowDialogFilter,
        dateUpdate,
        dynamicFilter,
        enableFilter,
        chatsNew,
        loadPin,
        chats,
        page,
        pageInbox,
        pageComment,
        pageLiveChat,
        pageSolved,
        indexFacebook,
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
