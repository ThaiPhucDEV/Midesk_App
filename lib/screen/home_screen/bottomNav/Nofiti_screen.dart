import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/screen/home_screen/bottomNav/messager/item_messager/item_messager.dart';
import 'package:midesk/screen/home_screen/bottomNav/notification/item_notitication/item_notification.dart';

class NotifiScreen extends StatefulWidget {
  const NotifiScreen({Key? key}) : super(key: key);

  @override
  State<NotifiScreen> createState() => _NotifiScreenState();
}

List<DropdownMenuItem<String>> get dropdownItems {
  List<DropdownMenuItem<String>> menuItems = [
    const DropdownMenuItem(child: Text("All"), value: "all"),
    const DropdownMenuItem(child: Text("Unread Notification"), value: "unread"),
    const DropdownMenuItem(
        child: Text(
          "Read all",
          style: TextStyle(color: Colors.red),
        ),
        value: "read_all"),
  ];
  return menuItems;
}

class _NotifiScreenState extends State<NotifiScreen> {
// ignore: prefer_typing_uninitialized_variables
  var size, width, height;
  String selectedValue = "all";
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    size = MediaQuery.of(context).size;
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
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
          // Padding(
          //   padding: const EdgeInsets.all(8.0),
          //   child: Row(
          //     children: [
          //       Expanded(
          //         flex: 1,
          //         child: Container(
          //           height: SizeExtension.safeBlockHorizontal! * 10,
          //           padding: const EdgeInsets.only(left: 10.0, right: 10.0),
          //           child: TextFormField(
          //             cursorColor: Colors.black,
          //             textAlign: TextAlign.justify,
          //             decoration: InputDecoration(
          //                 hintText: 'Search',
          //                 contentPadding:
          //                     const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
          //                 focusedBorder: OutlineInputBorder(
          //                   borderRadius: BorderRadius.circular(50.0),
          //                   borderSide: BorderSide(
          //                     color: colors,
          //                     width: 2.0,
          //                   ),
          //                 ),
          //                 enabledBorder: OutlineInputBorder(
          //                   borderRadius: BorderRadius.circular(50.0),
          //                   borderSide: BorderSide(
          //                     color: colors,
          //                     width: 10.0,
          //                   ),
          //                 ),
          //                 fillColor: colors,
          //                 filled: true,
          //                 border: OutlineInputBorder(
          //                     borderRadius: BorderRadius.circular(50)),
          //                 suffixIcon: const Icon(
          //                   Icons.search,
          //                   color: Colors.black87,
          //                 )),
          //           ),
          //         ),
          //       ),
          //       Expanded(
          //           flex: 1,
          //           child: Align(
          //             alignment: Alignment.centerRight,
          //             child: DropdownButton(
          //               value: selectedValue,
          //               items: dropdownItems,
          //               onChanged: (String? value) {},
          //             ),
          //           )),
          //       // Expanded(
          //       //   flex: 1,
          //       //   child: IconButton(
          //       //     onPressed: () {},
          //       //     icon: const Icon(Icons.more_vert),
          //       //   ),
          //       // ),
          //     ],
          //   ),
          // ),
          // Row(
          //   children: [
          //     const Expanded(
          //         flex: 5,
          //         child: Padding(
          //           padding: EdgeInsets.only(left: 20.0),
          //           child: Text(
          //             'All Notification',
          //             style: TextStyle(fontWeight: FontWeight.bold),
          //           ),
          //         )),
          //      Expanded(
          //         flex: 2,
          //         child: Align(
          //           alignment: Alignment.centerRight,
          //           child: DropdownButton(
          //               value: selectedValue, items: dropdownItems, onChanged: (String? value) {  },),
          //         )),
          //     // Expanded(
          //     //   flex: 1,
          //     //   child: IconButton(
          //     //     onPressed: () {},
          //     //     icon: const Icon(Icons.more_vert),
          //     //   ),
          //     // ),
          //   ],
          // ),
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
        // Align(
        //   alignment: Alignment.bottomLeft,
        //   child: Container(
        //       padding: const EdgeInsets.symmetric(
        //         horizontal: kDefaultPadding * 0.75,
        //         vertical: kDefaultPadding / 2,
        //       ),
        //       color: Colors.purpleAccent,
        //       child: const Padding(
        //         padding: EdgeInsets.only(bottom: 15.0, left: 15.0),
        //         child: Text(
        //           'Read All',
        //           style: TextStyle(
        //               fontWeight: FontWeight.bold, color: Colors.blue),
        //         ),
        //       )),
        // )
      ]),
    ));
  }

  _buildItem(BuildContext context) {
    return ListView.builder(
      itemBuilder: (context, index) => ItemNotifications(
          title: 'Notification 2',
          voidCallback: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => ChatScreen()));
          },
          name: 'B',
          description: 'Notification from Message'),
      itemCount: 14,
    );
  }
}
