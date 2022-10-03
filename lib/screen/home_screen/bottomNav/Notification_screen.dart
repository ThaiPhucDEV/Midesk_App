import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
// ignore: prefer_typing_uninitialized_variables
  var size, width, height;
  String selectedValue = "all";
  @override
  Widget build(BuildContext context) {
    Color colors = const Color.fromARGB(255, 223, 221, 221);
    return SafeArea(
        child: Container(
      margin: const EdgeInsets.only(top: 10.0),
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
              padding: EdgeInsets.only(left: 10.0, bottom: 10.0),
              child: Text(
                'Notifications',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              )),
          const Divider(
            thickness: 1,
          ),
          Expanded(
            flex: 10,
            child: SizedBox(
              child: _buildItem(context),
              height: 550.0,
            ),
          )
        ]),
      ]),
    ));
  }

  _buildItem(BuildContext context) {
    final SIPUAHelper _helper = SIPUAHelper();
    return ListView.builder(
      itemBuilder: (context, index) => ItemNotifications(
          title: 'Notification 2',
          voidCallback: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => ChatsScreen(_helper)));
          },
          name: 'B',
          description: 'Notification from Message'),
      itemCount: 14,
    );
  }
}
