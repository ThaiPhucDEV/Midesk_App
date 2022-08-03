import 'package:flutter/material.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/model/chat/Chat.dart';
import 'package:midesk/screen/chat/chats_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

class NotifiScreen extends StatefulWidget {
  const NotifiScreen({Key? key}) : super(key: key);

  @override
  State<NotifiScreen> createState() => _NotifiScreenState();
}

class _NotifiScreenState extends State<NotifiScreen> {
// ignore: prefer_typing_uninitialized_variables
  var size, width, height;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              height: MediaQuery.of(context).size.height * 0.06,
              padding:const EdgeInsets.only(left: 10.0, top: 10.0),
              child: const Text(
                'Notifications',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              )),
          Expanded(
            flex: 1,
            child: Row(
              children: [
                const Expanded(
                    flex: 6,
                    child: Padding(
                      padding: EdgeInsets.only(left: 10.0),
                      child: Text(
                        'All Notification',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )),
                const Expanded(
                    flex: 1,
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'All',
                          style: TextStyle(
                              color: Colors.blue, fontWeight: FontWeight.bold),
                        ))),
                Expanded(
                  flex: 1,
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
                ),
              ],
            ),
          ),
          const Divider(
            thickness: 1,
          ),
          Expanded(
            flex: 10,
            child: Container(
              child: _buildItem(context),
              height: 550.0,
            ),
          )
        ]),
        const Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: EdgeInsets.only(bottom: 15.0, left: 15.0),
              child: Text(
                'Read All',
                textAlign: TextAlign.center,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.blue,),
              ),
            )
            )
      ]),
    ));
  }

  _buildItem(BuildContext contextt) {
    final SIPUAHelper _helper = SIPUAHelper();
    return ListView.builder(
      itemBuilder: (context, index) => ItemNotifications(
          title: 'Notification 2',
          voidCallback: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) =>  ChatsScreen(_helper)));
          },
          name: 'B',
          description: 'Notification from Message'),
      itemCount: 14,
    );
  }
}
