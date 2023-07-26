import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';

import '../../../libs/src/sip_ua_helper.dart';
import '../../../model/chat/ChatMessage.dart';
import '../../../model/home/contacts/contact.dart';
import '../../../model/home/ticket/ticket/newcontact.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../home_screen/bottomNav/ticket/screen/screen_newTicket.dart';

class ArgWebView {
  final String url;
  final String title;

  ArgWebView(this.url, this.title);
}

class ArgChatPage {
  ChatMessage chat;
  int flag;
  String key;
  ArgChatPage(this.chat, this.key, this.flag);
}

class ArgNewTicket {
  Contact newContact;
  NewScreen newScreen = NewScreen.newticket;

  ArgNewTicket(
      {this.newContact = const Contact.empty(),
      this.newScreen = NewScreen.newticket});
}

class ArgInforContact {
  final int id;
  typeScreen? type;

  ArgInforContact({this.id = -1, this.type});
}

class ArgSeemore {
  final String id;
  final List<Tags> tag;
  final int is_isdelete;
  final String label;
  final bool checkPer;

  ArgSeemore(
      {this.id = '',
      this.checkPer = false,
      this.tag = const [],
      this.is_isdelete = -1,
      this.label = ''});
}

class ArgDetailTicket {
  final int id;
  final int index;
  final int isDeleted;

  ArgDetailTicket({this.id = 0, this.index = -1, this.isDeleted = 0});
}
