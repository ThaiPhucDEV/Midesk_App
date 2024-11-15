import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/service/libs/dart_sip/src/mifone_helper.dart';
import '../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../model/chat/ChatMessage.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../../home_screen/home_screen.dart';

class ArgWebView {
  final String url;
  final String title;

  ArgWebView(this.url, this.title);
}

class ArgChatPage {
  ChatMessage chat;
  int flag;
  String key;
  int idChat;
  String avatar;
  ArgChatPage(this.chat, this.key, this.flag, this.avatar, this.idChat);
}

class ArgCallingPage {
  final String displayName;
  final bool isFromPusher;
  final bool isCallOut;
  final bool isLaunchedApp;
  Call? currCall;
  final String extension;
  ArgCallingPage(
      {required this.displayName,
      this.isFromPusher = false,
      required this.isCallOut,
      this.isLaunchedApp = false,
      this.currCall,
      required this.extension});
}

class ArgNewTicket {
  Contact newContact;
  int idRequest;
  int? parentId;
  String phone;
  String nameRequest;
  NewScreen newScreen = NewScreen.newticket;

  Contact convertToContact(String nameRequest, int idRequest, String phone, int idParent, String email) {
    Contact data = Contact(fullname: nameRequest, id: idRequest, phone: [phone], dateCreate: idParent, email: [email]);
    return data;
  }

  ArgNewTicket(
      {this.idRequest = -1,
      this.parentId = -1,
      this.phone = '',
      this.nameRequest = '',
      this.newContact = const Contact.empty(),
      this.newScreen = NewScreen.newticket});
}

class ArgInforContact {
  final int id;
  TypeContact tContact;
  TypeScreen? type;
  String idKey;
  String contactType;

  ArgInforContact({this.id = -1, this.type, required this.tContact, this.idKey = '', this.contactType = 'contact'});
}

class ArgSeemore {
  final String id;
  final List<Tags> tag;
  final int is_isdelete;
  final String label;
  final bool checkPer;

  ArgSeemore({this.id = '', this.checkPer = false, this.tag = const [], this.is_isdelete = -1, this.label = ''});
}

class ArgDetailTicket {
  final int id;
  PreviousScreen screen;
  ArgDetailTicket({
    this.id = 0,
    this.screen = PreviousScreen.Home,
  });
}

class ArgChatDetail {
  ChatMessage chats;
  String avatar;
  String idKey;
  String? typeChat;
  int countNewChat;
  int idChat;
  int flag;
  List<ChatMessage> newChats;
  bool isFromFCM;

  ArgChatDetail(
      {required this.chats,
      required this.idKey,
      this.typeChat = '',
      this.isFromFCM = false,
      required this.idChat,
      required this.avatar,
      required this.flag,
      this.countNewChat = -1,
      this.newChats = const []});
}
