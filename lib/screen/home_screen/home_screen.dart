import 'dart:io';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Customer_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/Setting_screen.dart';
import 'bottomNav/Ticket_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  int selectedIndex = 0;
  final Widget ticket = TicketScreen();
  int bottomSelectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    print(SizeExtension.safeBlockHorizontal! * 10);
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
                  ? (SizeExtension.safeBlockHorizontal! * 2.5)
                  : (SizeExtension.safeBlockHorizontal! * 2.5),
              unselectedFontSize: SizeExtension.safeBlockHorizontal! * 2.5,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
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
                //     if (permissonss.monitorChat?.first == 'view')
                BottomNavigationBarItem(
                    label: 'Messenger',
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Image.asset(
                        'assets/images/chatt.png',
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
      ),
    );
  }

  _buildBody() {
    final SIPUAHelper _helper = SIPUAHelper();
    if (selectedIndex == 0) {
      return TicketScreen();
    } else if (selectedIndex == 1) {
      return ChatsScreen(_helper);
    } else if (this.selectedIndex == 2) {
      return const CustomerScreen();
    } else if (this.selectedIndex == 3) {
      return const NotifiScreen();
    } else if (this.selectedIndex == 4) {
      return const SettingScreen();
    } else {
      return TicketScreen();
    }
  }
}
