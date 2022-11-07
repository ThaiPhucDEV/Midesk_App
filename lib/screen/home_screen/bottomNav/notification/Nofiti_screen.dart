import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/model/chat/Chat.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

class NotifiScreen extends StatefulWidget {
  const NotifiScreen({Key? key}) : super(key: key);

  @override
  State<NotifiScreen> createState() => _NotifiScreenState();
}

class _NotifiScreenState extends State<NotifiScreen> {
// ignore: prefer_typing_uninitialized_variables
  var size, width, height;
  _buildAppBar() {
    return const Text(
      'Notifications',
      style: TextStyle(
        color: Colors.black,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: _buildAppBar(),
        centerTitle: true,
        backgroundColor: '#69BC86'.ConvertHextoColor(),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
    );
  }

  _buildItem(BuildContext contextt) {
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
