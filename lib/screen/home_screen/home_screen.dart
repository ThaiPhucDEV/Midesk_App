// ignore_for_file: use_build_context_synchronously, unused_local_variable, prefer_interpolation_to_compose_strings
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_callkeep/flutter_callkeep.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/call/bloc_call_event.dart';
import 'package:midesk/bloc/call/bloc_call_state.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/chat/call/call_incoming.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/contact/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/Ticket_screen.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import '../../bloc/call/bloc_call.dart';
import '../../model/user/User.dart';
import '../../utils/app_string.dart';
import '../../utils/preference_utils.dart';
import '../chat/chat_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/screen/Setting_screen.dart';
import 'bottomNav/ticket/component/show_hidden_bottombar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ScrollController scrollController = ScrollController();
  ScrollController homecontroller = ScrollController();
  var auth = Authorize();
  late TicketNewCubit cubit;
  late TicketDetailCubit cubitDetail;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  String deviceTokenVOIP = "";
  int count = 1;
  late final CallBloc bloc;

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  void initState() {
    scrollController = ScrollController();
    init();
    bloc = CallBloc();
    bloc.add(FetchConfigEvent());
    super.initState();
  }

  Future<void> getDevicePushTokenVoIP() async {
    deviceTokenVOIP = await CallKeep.instance.getDevicePushTokenVoIP();
    PreferenceUtils.setString("key-tokenVOIP", deviceTokenVOIP);
    print("[Device Token Push VoIP:  $deviceTokenVOIP]");
  }

  init() async {
    var data = User.fromJson(userMap);
    String deviceToken = await getDeviceToken();
    print("TOKEN PUSH NOTIFICATION  [$deviceToken]");
    PreferenceUtils.setString("key-tokenFirebase", deviceTokenVOIP);
    String platformDevice = await getPlatform();
    String? deviceId = await _getId();
    String? deviceName = await _getDeviceName();

    await FirebaseTokenRepository()
        .insertToken(deviceToken, platformDevice, deviceId!, deviceName!,
            data.data_user.agent_id, data.data_user.extension)
        .then((value) => {
              print("[PUSH TOKEN TO SERVER]  ${value.toString()}"),
            });
    await getDevicePushTokenVoIP();
  }

  int selectedIndex = 0;

  int bottomSelectedIndex = 0;
  bool statusCallback = false;

  @override
  Widget build(BuildContext context) {
    auth.init(userMap);
    SizeExtension().init(context);

    return BlocProvider(
        create: (context) => bloc,
        child: Builder(builder: (context) {
          return BlocListener<CallBloc, CallBlocState>(
            listenWhen: (prev, curr) {
              return curr is FetchConfigSuccess ||
                  curr is RegisterCallLoaded ||
                  curr is IncomingCallState;
            },
            listener: (context, state) {
              print('Day la STATE   ${state.toString()}');
              if (state is IncomingCallState) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            CallIncomingWidgets(state.remoteCall, 'Incoming Call')));
              }
            },
            child: WillPopScope(
                onWillPop: () async {
                  return false;
                },
                child: Scaffold(
                  bottomNavigationBar: ShowHideBottomBar(
                    scrollController: scrollController,
                    height: Platform.isIOS
                        ? (SizeExtension.safeBlockVertical! * 10)
                        : (SizeExtension.safeBlockVertical! * 6.8),
                    child: BottomNavigationBar(
                        selectedFontSize: Platform.isIOS
                            ? (SizeExtension.safeBlockHorizontal! * 2.5)
                            : (SizeExtension.safeBlockHorizontal! * 2.5),
                        unselectedFontSize:
                            SizeExtension.safeBlockHorizontal! * 2.5,
                        selectedLabelStyle:
                            const TextStyle(fontWeight: FontWeight.bold),
                        unselectedItemColor: Colors.black,
                        selectedItemColor: Colors.blue,
                        backgroundColor: kF4F4F4,
                        items: <BottomNavigationBarItem>[
                          BottomNavigationBarItem(
                            activeIcon: Padding(
                              padding: const EdgeInsets.only(bottom: 5.0),
                              child: Image.asset(
                                'assets/images/ticket.png',
                                color: kBlueColor,
                                width: SizeExtension.safeBlockVertical! * 8,
                                height: SizeExtension.safeBlockHorizontal! * 6,
                              ),
                            ),
                            label: AppString.textTicket,
                            icon: Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Image.asset(
                                'assets/images/ticket.png',
                                width: SizeExtension.safeBlockVertical! * 8,
                                height: SizeExtension.safeBlockHorizontal! * 6,
                              ),
                            ),
                          ),
                          if (auth.IsView('social'))
                            BottomNavigationBarItem(
                                activeIcon: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Image.asset(
                                    'assets/images/chatt.png',
                                    color: kBlueColor,
                                    width: SizeExtension.safeBlockVertical! * 8,
                                    height:
                                        SizeExtension.safeBlockHorizontal! * 6,
                                  ),
                                ),
                                label: AppString.textMessage,
                                icon: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Image.asset(
                                    'assets/images/chatt.png',
                                    width: SizeExtension.safeBlockVertical! * 8,
                                    height:
                                        SizeExtension.safeBlockHorizontal! * 6,
                                  ),
                                )),
                          BottomNavigationBarItem(
                              activeIcon: Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Image.asset(
                                  'assets/images/people.png',
                                  color: kBlueColor,
                                  width: SizeExtension.safeBlockVertical! * 8,
                                  height:
                                      SizeExtension.safeBlockHorizontal! * 6,
                                ),
                              ),
                              label: AppString.textContact,
                              icon: Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Image.asset(
                                  'assets/images/people.png',
                                  width: SizeExtension.safeBlockVertical! * 8,
                                  height:
                                      SizeExtension.safeBlockHorizontal! * 6,
                                ),
                              )),
                          if (auth.IsView('social'))
                            BottomNavigationBarItem(
                                activeIcon: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Image.asset(
                                    'assets/images/bell_ring.png',
                                    color: kBlueColor,
                                    width: SizeExtension.safeBlockVertical! * 8,
                                    height:
                                        SizeExtension.safeBlockHorizontal! * 6,
                                  ),
                                ),
                                label: AppString.textNotification,
                                icon: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Stack(children: [
                                    Image.asset(
                                      'assets/images/bell_ring.png',
                                      width:
                                          SizeExtension.safeBlockVertical! * 8,
                                      height:
                                          SizeExtension.safeBlockHorizontal! *
                                              6,
                                    ),
                                  ]),
                                )),
                          BottomNavigationBarItem(
                              activeIcon: Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Image.asset(
                                  'assets/images/settings.png',
                                  color: kBlueColor,
                                  width: SizeExtension.safeBlockVertical! * 8,
                                  height:
                                      SizeExtension.safeBlockHorizontal! * 6,
                                ),
                              ),
                              label: AppString.textSetting,
                              icon: Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: Image.asset(
                                  'assets/images/settings.png',
                                  width: SizeExtension.safeBlockVertical! * 8,
                                  height:
                                      SizeExtension.safeBlockHorizontal! * 6,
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
                  body: BlocBuilder<CallBloc, CallBlocState>(
                      builder: (context, state) {
                    // if (state is FetchConfigSuccess) {
                    //   return _buildBody();
                    // }
                    return _buildBody();
                  }),
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.centerFloat,
                  floatingActionButton: Container(
                    width: 320,
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: _buildActionButtons(),
                  ),
                )),
          );
        }));
  }

  onEvent(event) {
    if (!mounted) return;
    print("Event Listen Observer:  ${event.toString()}");
  }

  Widget _buildActionButtons() {
    try {
      String direct = MifoneSdkFlutter.instance.callDirect();
      print("Action Call:  $direct");
    } catch (e) {
      print("Loi exception:  ${e.toString()}");
    }

    return const SizedBox();
  }

  Future getDeviceToken() async {
    FirebaseMessaging.instance.requestPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String? deviceToken = await firebaseMessage.getToken();
    return (deviceToken == null) ? "" : deviceToken;
  }

  Future getPlatform() async {
    if (Platform.isAndroid) {
      print("Platform Android");
      return "Android";
    } else if (Platform.isIOS) {
      print("Platform IOS");
      return "IOS";
    }
  }

  Future<String?> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidDeviceInfo = await deviceInfo.androidInfo;
      print('====DEVICE ID===== ' + '${androidDeviceInfo.id}');
      return androidDeviceInfo.id;
    }
    return null;
  }

  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }

  _buildBody() {
    bool isCheckMess = (auth.IsView('social'));
    bool isCheckContact = (auth.IsView('contact'));
    int index = selectedIndex + 1;
    if (isCheckMess == false) {
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
        case 1:
          return ContactScreen(scrollController: scrollController);
        case 2:
          return TicketScreen(scrollController: scrollController);
        default:
          return TicketScreen(scrollController: scrollController);
      }
    } else {
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
        case 1:
          return ChatsScreen(scrollController: scrollController);
        case 2:
          return ContactScreen(scrollController: scrollController);
        case 3:
          return NotifiScreen(controllerScroll: scrollController);
        case 4:
          return const SettingScreen();
        default:
          return TicketScreen(scrollController: scrollController);
      }
    }
  }

  Future<void> listenerEvent(Function? callback) async {
    try {
      CallKeep.instance.onEvent.listen((event) async {
        if (event == null) return;
        switch (event.type) {
          case CallKeepEventType.callAccept:
            final data = event.data as CallKeepCallData;
            print('call answered: ${data.toMap()}');
            MifoneSdkFlutter.instance.answer();

            if (callback != null) callback.call(event);
            break;
          case CallKeepEventType.callDecline:
            final data = event.data as CallKeepCallData;
            print('call declined: ${data.toMap()}');
            MifoneSdkFlutter.instance.hangup();
            if (callback != null) callback.call(data);
            break;
          default:
            break;
        }
      });
    } on Exception {}
  }
}
