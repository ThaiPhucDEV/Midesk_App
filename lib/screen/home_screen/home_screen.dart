// ignore_for_file: use_build_context_synchronously, unused_local_variable
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkeep/flutter_callkeep.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/home_screen/bottomNav/Contact_screen.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import '../../model/user/User.dart';
import '../../utils/app_string.dart';
import '../../utils/preference_utils.dart';
import '../chat/chat_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/Setting_screen.dart';
import 'bottomNav/Ticket_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'bottomNav/ticket/component/show_hidden_bottombar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class Call {
  Call(this.number);
  String number;
  bool held = false;
  bool muted = false;
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  ScrollController homecontroller = ScrollController();
  var auth = Authorize();
  late TicketNewCubit cubit;
  ScrollController scrollController = ScrollController();
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  late String _deviceTokenVOIP;

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  void initState() {
    scrollController = ScrollController();
    init();
    getDevicePushTokenVoIP();
    CallService().getCurrentCall();
    super.initState();
  }

  init() async {
    var data = User.fromJson(userMap);
    String deviceToken = await getDeviceToken();
    print("###### PRINT DEVICE TOKEN TO USE FOR PUSH NOTIFCIATION ######");
    print(deviceToken);
    String platformDevice = await getPlatform();
    String? deviceId = await _getId();
    String? deviceName = await _getDeviceName();
    await FirebaseTokenRepository()
        .insertToken(deviceToken, platformDevice, deviceId!, deviceName!,
            data.data_user.agent_id)
        .then((value) => {
              print("###### PRINT SUCCSESSFULLY PUSH TOKEN TO SERVER ######"),
              print(value),
              print(
                  "############################################################")
            });

    initSIPUser();
  }

  initSIPUser() async {
    await FirebaseTokenRepository().fetchUserConfig().then((value) => {
          print(
              "###### PRINT FirebaseTokenRepository PUSH TOKEN TO SERVER ######"),
          print("[PRINT VALUE CONFIG]  $value"),
          if (value == null)
            {
              // Fluttertoast.showToast(
              //   msg: "User is not connection!",
              //   toastLength: Toast.LENGTH_SHORT,
              //   gravity: ToastGravity.CENTER,
              //   timeInSecForIosWeb: 1,
              //   backgroundColor: const Color.fromARGB(255, 109, 109, 109),
              //   textColor: Colors.white,
              //   fontSize: 16.0,
              // )
              print("Can't connection with SIP"),
            }
          else
            {
              getSIP(value['data']['encrypted']),
              PreferenceUtils.setString("key-sip", value['data']['encrypted']),
            },
        });
  }

  Future<void> getDevicePushTokenVoIP() async {
    _deviceTokenVOIP = await CallKeep.instance.getDevicePushTokenVoIP();
    print("[Device Token Push VoIP:  $_deviceTokenVOIP]");
  }

  getSIP(String value) async {
    print('\n=================================================\n');
    print(value);
    String platformDevice = await getPlatform();
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = '${decodedData['wss']}';
    String ext = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = platformDevice;
    String appId = 'mitek.midesk.omi.build';
    String token = _deviceTokenVOIP;
    String? deviceName = await _getDeviceName();
    MifoneSdkFlutter.instance.setConfigureAccount(sipProxy, port, ext, password,
        domain, deviceName!, platform, appId, token, true);
  }

  incomingCallSIP() {
    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        // String direct = MifoneSdkFlutter.instance.callDirect();
        // if (direct == "INCOMING") {
        //   String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
        //   String callId = MifoneSdkFlutter.instance.getCallId();
        //   CallService().makeFakeCallInComing(callId: callId, name: remoteCall, phone: remoteCall);
        //   CallService().listenerEvent(onEvent, context, callId, remoteCall);
        // }
        // print(
        //     '----------------------------------- [TEST] ------------------------------------------');
        // print(event.state.toString());
        MifoneSdkFlutter.instance.setEventListener(
          (event) {
            if (event.state.toString() == 'CallStateEnum.CONNECTING') {
              String direct = MifoneSdkFlutter.instance.callDirect();
              if (direct == "INCOMING") {
                String remoteCall =
                    MifoneSdkFlutter.instance.getRemoteIdentity();
                String callId = MifoneSdkFlutter.instance.getCallId();
                CallService().makeFakeCallInComing(
                    callId: callId, name: remoteCall, phone: remoteCall);
                CallService()
                    .listenerEvent(onEvent, context, callId, remoteCall);
              }
            } else if (event.state.toString() == 'CallStateEnum.ENDED' ||
                event.state.toString() == 'CallStateEnum.FAILED') {
              CallService().endAllCalls();
              Navigator.pop(context);
            }
            print(
                '----------------------------------- [TEST] ------------------------------------------');
            print(event.state.toString());
          },
        );
      },
    );
  }

  onEvent(event) {
    return event;
  }

  int selectedIndex = 0;

  int bottomSelectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    auth.init(userMap);
    SizeExtension().init(context);
    incomingCallSIP();
    return WillPopScope(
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
                unselectedFontSize: SizeExtension.safeBlockHorizontal! * 2.5,
                selectedLabelStyle:
                    const TextStyle(fontWeight: FontWeight.bold),
                unselectedItemColor: Colors.black,
                // type: BottomNavigationBarType.fixed,
                selectedItemColor: Colors.blue,
                backgroundColor: kF4F4F4,
                items: <BottomNavigationBarItem>[
                  // user.permissions?.dashboardCskh != ["view"]
                  // if (user.permissions?.dashboardCskh.contains('view')??'')
                  // if (user.permissions!.dashboardCskh!.contains("views"))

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
                            height: SizeExtension.safeBlockHorizontal! * 6,
                          ),
                        ),
                        label: AppString.textMessage,
                        icon: Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Image.asset(
                            'assets/images/chatt.png',
                            width: SizeExtension.safeBlockVertical! * 8,
                            height: SizeExtension.safeBlockHorizontal! * 6,
                          ),
                        )),
                  BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Image.asset(
                          'assets/images/people.png',
                          color: kBlueColor,
                          width: SizeExtension.safeBlockVertical! * 8,
                          height: SizeExtension.safeBlockHorizontal! * 6,
                        ),
                      ),
                      label: AppString.textContact,
                      icon: Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Image.asset(
                          'assets/images/people.png',
                          width: SizeExtension.safeBlockVertical! * 8,
                          height: SizeExtension.safeBlockHorizontal! * 6,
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
                            height: SizeExtension.safeBlockHorizontal! * 6,
                          ),
                        ),
                        label: AppString.textNotification,
                        icon: Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Stack(children: [
                            Image.asset(
                              'assets/images/bell_ring.png',
                              width: SizeExtension.safeBlockVertical! * 8,
                              height: SizeExtension.safeBlockHorizontal! * 6,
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
                          height: SizeExtension.safeBlockHorizontal! * 6,
                        ),
                      ),
                      label: AppString.textSetting,
                      icon: Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Image.asset(
                          'assets/images/settings.png',
                          width: SizeExtension.safeBlockVertical! * 8,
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
        ));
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
      return androidDeviceInfo.id; // unique ID on Android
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
    int index = selectedIndex + 1;
    if (isCheckMess == false) {
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
        case 1:
          return ContactScreen(controllerScroll: scrollController);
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
          return ChatsScreen(
            scrollController: scrollController,
          );
        case 2:
          return ContactScreen(controllerScroll: scrollController);
        case 3:
          return NotifiScreen(controllerScroll: scrollController);
        case 4:
          return const SettingScreen();
        default:
          return TicketScreen(scrollController: scrollController);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    print("didChangeAppLifecycleState:  $state");
  }
}
