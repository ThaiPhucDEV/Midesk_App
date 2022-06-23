 
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:midesk/accessories/size/scale_size.dart'; 
import 'package:flutter/material.dart';
import 'package:midesk/screen/chat/call/call_stable.dart';
import 'package:midesk/screen/chat/components/chat_card.dart';
import 'package:midesk/screen/home_screen/bottomNav/messager/Messeage_screen.dart';
import 'package:midesk/screen/chat/messages/message_screen.dart';  
import '../../model/chat/Chat.dart';  
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({Key? key}) : super(key: key);

  @override
  _ChatsScreenState createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final int _selectedIndex = 1;
  bool extend = false;
  bool rmIcons = false;
  Color colors = const Color.fromARGB(255, 223, 221, 221);
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
      body: SafeArea(
        child: Container(
        margin: const EdgeInsets.only(top: 10.0),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
                padding: EdgeInsets.only(left: 10.0, bottom: 10.0),
                child: Text(
                  'Messenger',
                  style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
                )),
            Container(
              height: SizeExtension.safeBlockHorizontal! * 10,
              padding: const EdgeInsets.only(left: 10.0, right: 10.0),
              child: TextFormField(
                cursorColor: Colors.black,
                textAlign: TextAlign.justify,
                decoration: InputDecoration(
                    hintText: 'Search',
                    contentPadding: const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: BorderSide(
                        color: colors,
                        width: 2.0,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: BorderSide(
                        color: colors,
                        width: 10.0,
                      ),
                    ),
                    fillColor: colors,
                    filled: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50)),
                    suffixIcon: const Icon(
                      Icons.search,
                      color: Colors.black87,
                    )),
              ),
            ),
            const Divider(
              thickness: 1,
            ),
            Expanded(
              child: ListView.builder(
                itemCount: chatsData.length,
                itemBuilder: (context, index) => ChatCard(
                  chat: chatsData[index],
                  press: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MessagesScreen(),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ]),
      )),
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        spacing: 3,
        overlayColor: Colors.white,
        backgroundColor: Colors.green,
        animatedIconTheme: const IconThemeData.fallback(),
        shape: const CircleBorder(),
        children: [
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.call) : null,
            backgroundColor: Color.fromARGB(255, 98, 59, 241),
            foregroundColor: Colors.white,
            onTap: () =>Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CallContent(),
                    ),
                  ),
            onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          ),
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.account_circle) : null,
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            //label: 'First',
            onTap: () => setState(() => rmIcons = !rmIcons),
            onLongPress: () => debugPrint('FIRST CHILD LONG PRESS'),
          ),
          SpeedDialChild(
            child: !rmIcons ? const Icon(Icons.brush) : null,
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
            onTap: () => debugPrint('SECOND CHILD'),
          ),
           
        ],
      ),
    );
  }
}
