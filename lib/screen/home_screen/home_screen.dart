import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_cubit.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_state.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/home_screen/bottomNav/contact/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/Setting_screen.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../libs/src/sip_ua_helper.dart';
import '../../model/user/User.dart';
import '../../utils/app_string.dart';
import '../../utils/preference_utils.dart';
import '../chat/chat_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/ticket/Ticket_screen.dart';
import 'bottomNav/ticket/component/show_hidden_bottombar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ScrollController scrollController = ScrollController();
  ScrollController homecontroller = ScrollController();
  // late NotificationCubit notifications;
  var auth = Authorize();
  late TicketNewCubit cubit;
  late TicketDetailCubit cubitDetail;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    scrollController.dispose();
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
    await initSIPUser();
  }

  initSIPUser() async {
    await FirebaseTokenRepository().fetchUserConfig().then((value) => {
          print(
              "###### PRINT FirebaseTokenRepository PUSH TOKEN TO SERVER ######"),
          print(value['data']['encrypted']),
          getSIP(value['data']['encrypted']),
          PreferenceUtils.setString("key-sip", value['data']['encrypted']),
          print(
              "############################# [FirebaseTokenRepository] ###############################"),
          MifoneSdkFlutter.instance.setRegistrationStateEventListener((event) {
            print('STATE FROM REGISTER IS : ${event.state}');
            if (event.state == RegistrationStateEnum.NONE ||
                event.state == RegistrationStateEnum.UNREGISTERED) {
              // isHaveData = true;
              BlocProvider.of<TicketDetailCubit>(context)
                  .changeisRegistrantionSuccess(false);
              // emit(state.copyWith(isRegistrantionSuccess: true));
            } else {
              BlocProvider.of<TicketDetailCubit>(context)
                  .changeisRegistrantionSuccess(true);
            }
          })
        });
  }

  // String _deviceTokenVOIP = '';
  // Future<void> getDevicePushTokenVoIP() async {
  //   // _deviceTokenVOIP = await CallKeep.instance.getDevicePushTokenVoIP();
  //   PreferenceUtils.setString("key-tokenFirebase", _deviceTokenVOIP);
  //   print("[Device Token Push VoIP:  $_deviceTokenVOIP]");
  // }

  getSIP(String value) async {
    print('\n=================================================\n');
    print(value);
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    print('\n=================================================\n');

    print(parseData);
    print(decodedData['d']);
    String sipProxy = decodedData['pr'];
    String port = decodedData['wss'];
    String ext = decodedData['u'];
    String password = decodedData['p']; //@dmin123#$2020 dmfsdf3456536in1232020
    String domain = decodedData['d'];
    String platform = 'android';
    String appId = '12312312312312';
    String token = 'StringTokenFCM';
    String? deviceName = await _getDeviceName();
    MifoneSdkFlutter.instance.setConfigureAccount(sipProxy, port, ext, password,
        domain, deviceName!, platform, appId, token, false);
  }

  // void logout() {
  //   // BlocProvider.of<AuthenticationBloc>(context).add(LoggedOut());
  //   PreferenceUtils.remove("profile");
  // }

  // getEnv() async {
  //   final env = await AppEnvironment(version: 'v3').parseStringToMap(assetsFileName: '.env');
  //   print("Day la gia tri version khi chia ENV:  ${env}");
  // }
  @override
  void initState() {
    //getEnv();
    scrollController = ScrollController();
    //logout();
    init();
    cubitDetail = context.read<TicketDetailCubit>();
    scrollController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });

    super.initState();
  }

  int selectedIndex = 0;

  int bottomSelectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    auth.init(userMap);
    SizeExtension().init(context);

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

  //get device token to use for push notification
  Future getDeviceToken() async {
    //request user permission for push notification
    FirebaseMessaging.instance.requestPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String? deviceToken = await firebaseMessage.getToken();
    return (deviceToken == null) ? "" : deviceToken;
  }

  //get Platform
  Future getPlatform() async {
    if (Platform.isAndroid) {
      // Android-specific code
      print("Platform Android");
      return "Android";
    } else if (Platform.isIOS) {
      // iOS-specific code
      print("Platform IOS");
      return "IOS";
    }
  }

  // get UniqueDevice
  Future<String?> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      IosDeviceInfo iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidDeviceInfo = await deviceInfo.androidInfo;
      print('====DEVICE ID===== ' + '${androidDeviceInfo.id}');
      return androidDeviceInfo.id; // unique ID on Android
    }
    return null;
  }

  // get device name
  // get UniqueDevice
  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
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
          return TicketScreen(
            scrollController: scrollController,
          );
          break;
        case 1:
          return ContactScreen(scrollController: scrollController);
          break;
        case 2:
          return TicketScreen(scrollController: scrollController);
          break;
        default:
          return TicketScreen(scrollController: scrollController);
      }
    } else {
      // switch (selectedIndex) {
      //   case 0:
      //     return TicketScreen(scrollController: scrollController);
      //     break;
      //   case 1:
      //     return ContactScreen(controllerScroll: scrollController);
      //     break;
      //   case 2:
      //     return NotifiScreen(controllerScroll: scrollController);
      //     break;
      //   case 3:
      //     return SettingScreen();
      //     break;
      //   default:
      //     return TicketScreen(scrollController: scrollController);
      // }
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
          break;
        case 1:
          return ChatsScreen(
            SIPUAHelper(),
            scrollController: scrollController,
          );
          break;
        case 2:
          return ContactScreen(scrollController: scrollController);
          break;
        case 3:
          return NotifiScreen(controllerScroll: scrollController);
          break;
        case 4:
          return SettingScreen();
          break;
        default:
          return TicketScreen(scrollController: scrollController);
      }
    }
  }
}
