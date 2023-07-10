// ignore_for_file: use_build_context_synchronously, unused_local_variable
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkeep/flutter_callkeep.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/home_screen/bottomNav/Contact_screen.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:uuid/uuid.dart';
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

class _HomeScreenState extends State<HomeScreen> {
  ScrollController homecontroller = ScrollController();
  var auth = Authorize();
  late TicketNewCubit cubit;
  ScrollController scrollController = ScrollController();
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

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
          print(value['data']['encrypted']),
          getSIP(value['data']['encrypted']),
          print(
              "############################# [FirebaseTokenRepository] ###############################"),
        });
  }

  Future<void> getDevicePushTokenVoIP() async {
    var devicePushTokenVoIP = await CallKeep.instance.getDevicePushTokenVoIP();
    print("[Device Token Push VoIP:  $devicePushTokenVoIP]");
  }

  getSIP(String value) async {
    print('\n=================================================\n');
    print(value);
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = '${decodedData['wss']}';
    String ext = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = 'android';
    String appId = '12312312312312';
    String token = 'StringTokenFCM';
    String? deviceName = await _getDeviceName();
    MifoneSdkFlutter.instance.setConfigureAccount(sipProxy, port, ext, password,
        domain, deviceName!, platform, appId, token, false);
  }

  incomingCallSIP() {
    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        String direct = MifoneSdkFlutter.instance.callDirect();
        if (direct == "INCOMING") {
          String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
          String callId = MifoneSdkFlutter.instance.getCallId();
          CallService().makeFakeCallInComing(callId: callId, name: remoteCall, phone: remoteCall);
          CallService().listenerEvent(onEvent, context, callId, remoteCall);
        }
        print(
            '----------------------------------- [TEST] ------------------------------------------');
        print(event.state.toString());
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
                            // BlocBuilder<NotificationCubit, NotificationState>(
                            //   builder: (context, state) {
                            //     return state.total == 0
                            //         ? SizedBox()
                            //         : Positioned(
                            //             left: 28.0,
                            //             child: Container(
                            //               decoration: BoxDecoration(
                            //                   color: Colors.red,
                            //                   borderRadius:
                            //                       BorderRadius.circular(24)),
                            //               height: 12.0,
                            //               width: 12.0,
                            //               child: Text(
                            //                 state.total.toString(),
                            //                 style: TextStyleCustom
                            //                     .dynamicLightTextStyle(
                            //                         fontSize: 9.0,
                            //                         textColor: kWhiteColor),
                            //                 textAlign: TextAlign.center,
                            //               ),
                            //             ));
                            //   },
                            // )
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

  Future<void> makeFakeCallInComing({required String callId, required String name, required String phone}) async {
    final callKeepBaseConfig = CallKeepBaseConfig(
      appName: 'Done',
      androidConfig: CallKeepAndroidConfig(
        logo: 'ic_launcher',
        notificationIcon: 'ic_launcher',
        accentColor: '#34C7C2',
      ),
      iosConfig: CallKeepIosConfig(
          iconName: 'Icon',
          maximumCallGroups: 1,
          handleType: CallKitHandleType.generic),
    );

    print("Đây là CallId:  $callId");

    var uuid = Uuid().v4();
    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: uuid,
      contentTitle: "12391238917297",
      hasVideo: false,
      handle: phone,
      callerName: name,
      //extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.displayIncomingCall(config);
  }

}
