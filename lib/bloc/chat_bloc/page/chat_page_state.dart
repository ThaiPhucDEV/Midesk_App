part of 'chat_page_cubit.dart';

enum Status { init, loading, success, failure }

class ChatsPageState {
  List<List<BaseMessenger>> chatData;
  List<BaseMessenger> newDataListen;
  ChatContact chatContact;
  bool typing;
  String idKey;
  Status status;
  String fullname;
  String mess;
  int page;
  bool canLoadmore;
  List<XFile> imageList;
  ChatsPageState(
      {this.chatData = const [],
      this.canLoadmore = false,
      this.imageList = const [],
      this.newDataListen = const [],
      this.typing = false,
      this.fullname = '',
      this.idKey = '',
      this.chatContact = const ChatContact.empty(),
      this.page = 1,
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<List<BaseMessenger>>? chatData,
      List<BaseMessenger>? newData,
      bool? typing,
      List<XFile>? imageList,
      bool? canLoadmore,
      String? fullname,
      String? mess,
      ChatContact? chatContact,
      int? page,
      String? idKey,
      Status? status}) {
    return ChatsPageState(
        chatData: chatData ?? this.chatData,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        imageList: imageList ?? this.imageList,
        page: page ?? this.page,
        mess: mess ?? this.mess,
        newDataListen: newData ?? this.newDataListen,
        chatContact: chatContact ?? this.chatContact,
        idKey: idKey ?? this.idKey,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }
}
