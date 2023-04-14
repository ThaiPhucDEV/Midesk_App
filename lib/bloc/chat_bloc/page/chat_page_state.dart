part of 'chat_page_cubit.dart';

enum Status { init, loading, success, failure }

class ChatsPageState {
  List<BaseMessenger> messageDetails;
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
      {this.messageDetails = const [],
      this.canLoadmore = false,
      this.imageList = const [],
      this.typing = false,
      this.fullname = '',
      this.idKey = '',
      this.chatContact = const ChatContact.empty(),
      this.page = 1,
      this.status = Status.init,
      this.mess = ''});

  ChatsPageState copyWith(
      {List<BaseMessenger>? messageDetails,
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
        messageDetails: messageDetails ?? this.messageDetails,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        imageList: imageList ?? this.imageList,
        page: page ?? this.page,
        mess: mess ?? this.mess,
        chatContact: chatContact ?? this.chatContact,
        idKey: idKey ?? this.idKey,
        status: status ?? this.status,
        fullname: fullname ?? this.fullname,
        typing: typing ?? this.typing);
  }
}
