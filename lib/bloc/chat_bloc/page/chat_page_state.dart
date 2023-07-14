part of 'chat_page_cubit.dart';

enum Status { init, loading, success, failure }

class ChatsPageState {
  List<List<BaseMessenger>> chatData;
  List<BaseMessenger> newListen;
  ChatContact chatContact;
  bool typing;
  String idKey;
  Status status;
  String fullname;
  String mess;
  bool isVisible;
  int page;
  bool canLoadmore;
  List<XFile> imageList;
  bool isButton;
  ChatsPageState(
      {this.chatData = const [],
      this.canLoadmore = true,
      this.imageList = const [],
      this.newListen = const [],
      this.typing = false,
      this.isVisible = false,
      this.isButton = false,
      this.fullname = '',
      this.idKey = '',
      this.chatContact = const ChatContact.empty(),
      this.page = 1,
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<List<BaseMessenger>>? chatData,
      List<BaseMessenger>? newDataListen,
      bool? typing,
      List<XFile>? imageList,
      bool? canLoadmore,
      bool? isButton,
      bool? isVisible,
      String? fullname,
      String? mess,
      ChatContact? chatContact,
      int? page,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        isVisible: isVisible ?? this.isVisible,
        isButton: isButton ?? this.isButton,
        chatData: chatData ?? this.chatData,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        imageList: imageList ?? this.imageList,
        page: page ?? this.page,
        mess: mess ?? this.mess,
        newListen: newDataListen ?? this.newListen,
        chatContact: chatContact ?? this.chatContact,
        idKey: idKey ?? this.idKey,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }
}
