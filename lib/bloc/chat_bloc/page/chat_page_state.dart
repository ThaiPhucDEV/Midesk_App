part of 'chat_page_cubit.dart';

enum Status { init, loading, loadingBlur, success, loadmore, failure, noInternet, handleByStatusCode, loadFileFail, reconnectOA }

class EBaseMessenger {
  int index;
  BaseMessenger messenger;

  @override
  String toString() {
    return 'EBaseMessenger{index: $index, messenger: $messenger}';
  }

  EBaseMessenger({required this.index, required this.messenger});
  static EBaseMessenger convertPinToEBase(PinMess data) {
    DateTime dateTime = DateTime.parse(data.createdAt);
    String formattedDate = DateFormat('dd/MM HH:mm a').format(dateTime);

    return EBaseMessenger(
        index: data.messageIndex,
        messenger: BaseMessenger(message: data.content.message, name: data.createdName, userId: data.id, type: formattedDate
            // , datecreate: int.parse(data.createdAt),
            ));
  }
}

class ChatsPageState extends Equatable {
  bool chatSolved;
  bool isHideMoreAction;
  List<ChatDataChild> chatData;
  List<BaseMessenger> newListen;
  List<BaseMessenger> chatMessage;
  List<Template> templates;
  List<TagsChat> tags;
  int idContact;
  bool isBlockSendMessFB;
  bool typing;
  String idKey;
  Status status;
  Ticketdetail ticket;
  String fullname;
  String mess;
  Data data;
  bool isVisible;
  bool loadedPin;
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
  int pageSampleMess;
  String timeUpdate = '';
  List<EBaseMessenger> pinedList = [];
  int selectedPin;
  List<AgentOnline> agentsOnline;
  PostFaceBook postFb;
  bool chatEmpty;
  ChatsPageState(
      {this.chatData = const [],
      this.isHideMoreAction = false,
      this.postFb = const PostFaceBook.empty(),
      this.chatSolved = false,
      this.isBlockSendMessFB = false,
      this.canLoadmore = false,
      this.pinedList = const [],
      this.chatEmpty = false,
      this.isSended = false,
      this.tags = const [],
      this.templates = const [],
      this.agentsOnline = const [],
      this.chatMessage = const [],
      this.imageList = const [],
      this.newListen = const [],
      this.typing = false,
      this.ticket = const Ticketdetail.empty(),
      this.data = const Data.empty(),
      this.loadChatCheckTime = false,
      this.isVisible = false,
      this.newMess = false,
      this.loadedPin = false,
      this.fullname = '',
      this.timeUpdate = '',
      this.content = '',
      this.idKey = '',
      this.idChat = '',
      this.idContact = -1,
      this.pageSampleMess = 1,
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
      List<BaseMessenger>? chatMessage,
      List<TagsChat>? tags,
      List<AgentOnline>? agentsOnline,
      List<EBaseMessenger>? pinedList,
      bool? chatSolved,
      bool? isHideMoreAction,
      bool? typing,
      List<File>? imageList,
      List<Template>? templates,
      bool? canLoadmore,
      bool? newMess,
      bool? loadedPin,
      bool? isVisible,
      bool? isSended,
      PostFaceBook? postFb,
      String? fullname,
      String? timeUpdate,
      String? mess,
      String? content,
      String? idChat,
      Ticketdetail? ticket,
      int? pageSampleMess,
      int? idContact,
      int? countNewMess,
      int? selectedPin,
      int? page,
      int? sendByMe,
      bool? isBlockSendMessFB,
      bool? idTicket,
      bool? loadChatCheckTime,
      bool? chatEmpty,
      Data? data,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        pageSampleMess: pageSampleMess ?? this.pageSampleMess,
        chatSolved: chatSolved ?? this.chatSolved,
        chatEmpty: chatEmpty ?? this.chatEmpty,
        isBlockSendMessFB: isBlockSendMessFB ?? this.isBlockSendMessFB,
        isHideMoreAction: isHideMoreAction ?? this.isHideMoreAction,
        isVisible: isVisible ?? this.isVisible,
        chatMessage: chatMessage ?? this.chatMessage,
        chatData: chatData ?? this.chatData,
        timeUpdate: timeUpdate ?? this.timeUpdate,
        agentsOnline: agentsOnline ?? this.agentsOnline,
        tags: tags ?? this.tags,
        postFb: postFb ?? this.postFb,
        loadedPin: loadedPin ?? this.loadedPin,
        selectedPin: selectedPin ?? this.selectedPin,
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
        idContact: idContact ?? this.idContact,
        ticket: ticket ?? this.ticket,
        idChat: idChat ?? this.idChat,
        idKey: idKey ?? this.idKey,
        pinedList: pinedList ?? this.pinedList,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        pageSampleMess,
        chatEmpty,
        chatSolved,
        isHideMoreAction,
        postFb,
        isBlockSendMessFB,
        timeUpdate,
        agentsOnline,
        loadedPin,
        chatData,
        canLoadmore,
        selectedPin,
        templates,
        chatMessage,
        tags,
        pinedList,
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
        idContact,
        page,
        sendByMe,
        countNewMess,
        idTicket,
        status,
        mess
      ];
}
