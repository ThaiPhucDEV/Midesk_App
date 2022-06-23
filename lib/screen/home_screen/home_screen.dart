
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/screen/chat/chats_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Customer_screen.dart'; 
import 'package:midesk/screen/home_screen/bottomNav/Search_screen.dart';

import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/Setting_screen.dart';
import 'bottomNav/ticket/Ticket_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final Widget ticket = TicketScreen();
  int bottomSelectedIndex = 0;
  final Widget search = SearchScreen();
  final Widget customer = CustomerScreen();
  final Widget notifi = NotifiScreen();
  final Widget setting = SettingScreen();
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
<<<<<<< HEAD
    print(SizeExtension.safeBlockHorizontal! * 10);
    print(SizeExtension.safeBlockHorizontal! * 10);
    print(SizeExtension.safeBlockHorizontal! * 10);
    print(SizeExtension.safeBlockHorizontal! * 10);
    print(SizeExtension.safeBlockHorizontal! *
        10); //khi pull source,xu ly pubspect

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        bottomNavigationBar: SizedBox(
          height: Platform.isIOS
              ? (SizeExtension.safeBlockVertical! * 14)
              : (SizeExtension.safeBlockVertical! * 10),
          child: BottomNavigationBar(
              selectedFontSize: Platform.isIOS
                  ? (SizeExtension.safeBlockHorizontal! * 3)
                  : (SizeExtension.safeBlockHorizontal! * 3),
              unselectedFontSize: SizeExtension.safeBlockHorizontal! * 3,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.bold),
              unselectedItemColor: Colors.black,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Colors.blue,
              backgroundColor: Colors.white,
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  label: 'Ticket',
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Image.asset(
                      'assets/images/ticket.png',
                      width: SizeExtension.safeBlockVertical! * 7,
                      height: SizeExtension.safeBlockHorizontal! * 6.5,
                    ),
                  ),
                ),
                BottomNavigationBarItem(
                    label: 'Messenger',
                    icon: Padding(
                      padding: EdgeInsets.only(bottom: 10.0),
                      child: Image.asset(
                        'assets/images/chat.png',
                        width: SizeExtension.safeBlockVertical! * 7,
                        height: SizeExtension.safeBlockHorizontal! * 6,
                      ),
                    )),
                BottomNavigationBarItem(
                    label: 'Customer',
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Image.asset(
                        'assets/images/people.png',
                        width: SizeExtension.safeBlockVertical! * 7,
                        height: SizeExtension.safeBlockHorizontal! * 6.5,
                      ),
                    )),
                BottomNavigationBarItem(
                    label: 'Notification',
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Image.asset(
                        'assets/images/bell_ring.png',
                        width: SizeExtension.safeBlockVertical! * 7,
                        height: SizeExtension.safeBlockHorizontal! * 6,
                      ),
                    )),
                BottomNavigationBarItem(
                    label: 'Settings',
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Image.asset(
                        'assets/images/settings.png',
                        width: SizeExtension.safeBlockVertical! * 7,
                        height: SizeExtension.safeBlockHorizontal! * 6,
                      ),
                    )),
              ],
              currentIndex: bottomSelectedIndex,
              onTap: (index) {
                setState(() {
                  bottomSelectedIndex = index;
                  selectedIndex = index;
                });
              }),
        ),
        body: _buildBody(),
=======
    return Scaffold(
      bottomNavigationBar: SizedBox(
        height: Platform.isIOS
            ? (SizeExtension.safeBlockVertical! * 14)
            : (SizeExtension.safeBlockVertical! * 10),
        child: BottomNavigationBar(
            selectedFontSize: Platform.isIOS
                ? (SizeExtension.safeBlockHorizontal! * 3)
                : (SizeExtension.safeBlockHorizontal! * 3),
            unselectedFontSize: SizeExtension.safeBlockHorizontal! * 3,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            // unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedItemColor: Colors.black,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.blue,
            backgroundColor: Colors.white,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                label: 'Ticket',
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/images/ticket.png',
                    width: SizeExtension.safeBlockVertical! * 7,
                    height: SizeExtension.safeBlockHorizontal! * 6.5,
                  ),
                ),
              ),
              BottomNavigationBarItem(
                  label: 'Messenger',
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 10.0),
                    child: Image.asset(
                      'assets/images/chat.png',
                      width: SizeExtension.safeBlockVertical! * 7,
                      height: SizeExtension.safeBlockHorizontal! * 6,
                    ),
                  )),
              BottomNavigationBarItem(
                label: 'Customer',
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Image.asset(
                    'assets/images/ticket.png',
                    width: SizeExtension.safeBlockVertical! * 7,
                    height: SizeExtension.safeBlockHorizontal! * 6.5,
                  ),
                ),
              ),
              BottomNavigationBarItem(
                  label: 'Notification',
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Image.asset(
                      'assets/images/bell_ring.png',
                      width: SizeExtension.safeBlockVertical! * 7,
                      height: SizeExtension.safeBlockHorizontal! * 6,
                    ),
                  )),
              BottomNavigationBarItem(
                  label: 'Settings',
                  icon: Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Image.asset(
                      'assets/images/settings.png',
                      width: SizeExtension.safeBlockVertical! * 7,
                      height: SizeExtension.safeBlockHorizontal! * 6,
                    ),
                  )),
            ],
            currentIndex: bottomSelectedIndex,
            onTap: (index) {
              setState(() {
                bottomSelectedIndex = index;
                selectedIndex = index;
              });
            }),
>>>>>>> 698a9d41d408a60100f457cd3453cf517ec4f316
      ),
    );
  }

  Text _customeText(String txt) {
    return Text(
      txt,
      style: TextStyle(fontWeight: FontWeight.bold),
    );
  }

  _buildBody() {
    if (selectedIndex == 0) {
      return TicketScreen();
    } else if (selectedIndex == 1) {
      return ChatsScreen();
    } else if (this.selectedIndex == 2) {
      return CustomerScreen();
    } else if (this.selectedIndex == 3) {
      return NotifiScreen();
    } else if (this.selectedIndex == 4) {
      return SettingScreen();
    } else {
      return TicketScreen();
    }

    // return PageView(
    //   children: [
    //     TicketScreen(),
    //     SearchScreen(),
    //     CustomerScreen(),
    //     NotifiScreen(),
    //     SettingScreen()
    //   ],
    //   onPageChanged: (index) {
    //     setState(() {
    //       bottomSelectedIndex = index;
    //       selectedIndex =index;
    //     });
    //   },
    // );
  }
}