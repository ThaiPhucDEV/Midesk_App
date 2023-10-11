part of 'chat_page_cubit.dart';

enum Status { init, loading, success, failure }

class ChatsPageState {
  List<List<BaseMessenger>> chatData;
  List<BaseMessenger> newListen;
  ChatContact chatContact;
  bool typing;
  String idKey;
  Status status;
  Ticketdetail ticket;
  String fullname;
  String mess;
  Data data;
  bool isVisible;
  int page;
  bool canLoadmore;
  List<XFile> imageList;
  bool isButton;
  bool idTicket;
  bool newMess;
  String idChat;
  ChatsPageState(
      {this.chatData = const [],
      this.canLoadmore = false,
      this.imageList = const [],
      this.newListen = const [],
      this.typing = false,
      this.ticket = const Ticketdetail.empty(),
      this.data = const Data.empty(),
      this.isVisible = false,
      this.isButton = false,
      this.newMess = false,
      this.fullname = '',
      this.idKey = '',
      this.idChat = '',
      this.chatContact = const ChatContact.empty(),
      this.page = 1,
      this.idTicket = false,
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<List<BaseMessenger>>? chatData,
      List<BaseMessenger>? newListen,
      bool? typing,
      List<XFile>? imageList,
      bool? canLoadmore,
      bool? isButton,
      bool? newMess,
      bool? isVisible,
      String? fullname,
      String? mess,
      String? idChat,
      Ticketdetail? ticket,
      ChatContact? chatContact,
      int? page,
      bool? idTicket,
      Data? data,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        isVisible: isVisible ?? this.isVisible,
        chatData: chatData ?? this.chatData,
        idTicket: idTicket ?? this.idTicket,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        imageList: imageList ?? this.imageList,
        page: page ?? this.page,
        data: data ?? this.data,
        mess: mess ?? this.mess,
        newMess: newMess ?? this.newMess,
        newListen: newListen ?? this.newListen,
        chatContact: chatContact ?? this.chatContact,
        ticket: ticket ?? this.ticket,
        idChat: idChat ?? this.idChat,
        idKey: idKey ?? this.idKey,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }
}
