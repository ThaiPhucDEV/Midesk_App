part of 'chat_page_cubit.dart';

enum Status { init, loading, loadingBlur, success, loadmore, failure, noInternet, handleByStatusCode, loadFileFail }

class ChatsPageState extends Equatable {
  List<ChatDataChild> chatData;
  List<BaseMessenger> newListen;
  List<BaseMessenger> chatData2;
  List<Template> templates;
  List<TagsChat> tags;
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
  bool loadChatCheckTime;
  List<File> imageList;
  bool? isSended;
  bool idTicket;
  bool newMess;
  String idChat;
  String content;
  int countNewMess;
  int sendByMe;
  List<int> messPins;
  int selectedPin;
  ChatsPageState(
      {this.chatData = const [],
      this.canLoadmore = false,
      this.isSended = false,
      this.tags = const [],
      this.templates = const [],
      this.chatData2 = const [],
      this.messPins = const [],
      this.imageList = const [],
      this.newListen = const [],
      this.typing = false,
      this.ticket = const Ticketdetail.empty(),
      this.data = const Data.empty(),
      this.loadChatCheckTime = false,
      this.isVisible = false,
      this.newMess = false,
      this.fullname = '',
      this.content = '',
      this.idKey = '',
      this.idChat = '',
      this.chatContact = const ChatContact.empty(),
      this.page = 1,
      this.sendByMe = 1,
      this.selectedPin = 0,
      this.countNewMess = 0,
      this.idTicket = false,
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<ChatDataChild>? chatData,
      List<BaseMessenger>? newListen,
      List<BaseMessenger>? chatData2,
      List<TagsChat>? tags,
      bool? typing,
      List<File>? imageList,
      List<int>? messPins,
      List<Template>? templates,
      bool? canLoadmore,
      bool? newMess,
      bool? isVisible,
      bool? isSended,
      String? fullname,
      String? mess,
      String? content,
      String? idChat,
      Ticketdetail? ticket,
      ChatContact? chatContact,
      int? countNewMess,
      int? selectedPin,
      int? page,
      int? sendByMe,
      bool? idTicket,
      bool? loadChatCheckTime,
      Data? data,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        isVisible: isVisible ?? this.isVisible,
        chatData2: chatData2 ?? this.chatData2,
        chatData: chatData ?? this.chatData,
        tags: tags ?? this.tags,
        selectedPin: selectedPin ?? this.selectedPin,
        messPins: messPins ?? this.messPins,
        templates: templates ?? this.templates,
        isSended: isSended ?? this.isSended,
        idTicket: idTicket ?? this.idTicket,
        sendByMe: sendByMe ?? this.sendByMe,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        imageList: imageList ?? this.imageList,
        page: page ?? this.page,
        countNewMess: countNewMess ?? this.countNewMess,
        data: data ?? this.data,
        loadChatCheckTime: loadChatCheckTime ?? this.loadChatCheckTime,
        content: content ?? this.content,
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

  @override
  // TODO: implement props
  List<Object?> get props => [
        chatData,
        canLoadmore,
        messPins,
        selectedPin,
        templates,
        chatData2,
        tags,
        isSended,
        imageList,
        newListen,
        typing,
        ticket,
        data,
        loadChatCheckTime,
        isVisible,
        newMess,
        fullname,
        content,
        idKey,
        idChat,
        chatContact,
        page,
        sendByMe,
        countNewMess,
        idTicket,
        status,
        mess
      ];
}
