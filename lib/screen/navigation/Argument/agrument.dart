import '../../../model/home/contacts/contact.dart';

class ArgWebView {
  final String url;
  final String title;

  ArgWebView(this.url, this.title);
}

class ArgInforContact {
  final Contact contact;
  final int id;

  ArgInforContact({this.contact = const Contact.empty(), this.id = -1});
}

class ArgSeemore {
  final String id;
  final bool checkPer;

  ArgSeemore({this.id = '', this.checkPer = false});
}

class ArgDetailTicket {
  final int id;
  final String titleTicket;
  final int index;

  ArgDetailTicket({this.id = 0, this.titleTicket = '', this.index = -1});
}
