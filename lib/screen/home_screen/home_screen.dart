// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/screen/chat/chats_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Customer_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Notification_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Search_screen.dart';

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
  final Widget notification = NotificationScreen();
  final Widget setting = SettingScreen();
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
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
                  label: 'Message',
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
    );
  }

  // ignore: unused_element
  Text _customerText(String txt) {
    return Text(
      txt,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  _buildBody() {
    if (selectedIndex == 0) {
      return TicketScreen();
    } else if (selectedIndex == 1) {
      return const ChatsScreen();
    } else if (selectedIndex == 2) {
      return const CustomerScreen();
    } else if (selectedIndex == 3) {
      return const NotificationScreen();
    } else if (selectedIndex == 4) {
      return const SettingScreen();
    } else {
      return TicketScreen();
    }
  }
}
