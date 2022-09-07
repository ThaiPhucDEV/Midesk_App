import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Customer_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Search_screen.dart';
import 'package:midesk/util/preference_utils.dart';
import 'dart:convert' show jsonDecode, jsonEncode;
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/Setting_screen.dart';
import 'bottomNav/Ticket_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TicketRepository res;
  @override
  void initState() {
    super.initState();
    res = TicketRepository();
  }

  int selectedIndex = 0;
  final Widget ticket = TicketScreen();
  int bottomSelectedIndex = 0;

  final Widget search = const SearchScreen();
  final Widget customer = const CustomerScreen();
  final Widget notifi = const NotifiScreen();
  final Widget setting = const SettingScreen();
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

  Text _customeText(String txt) {
    return Text(
      txt,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }

  _buildBody() {
    final SIPUAHelper _helper = SIPUAHelper();
    if (selectedIndex == 0) {
      // return BlocProvider(
      //   create: (context) => TicketsCubit(),
      //   child:
      return TicketScreen();
      // );
    } else if (selectedIndex == 1) {
      //return ChatListScreens(_helper);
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
