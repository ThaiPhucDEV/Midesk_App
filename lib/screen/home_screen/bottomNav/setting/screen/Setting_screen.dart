// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print, sort_child_properties_last, unnecessary_string_interpolations

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_cubit.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/respository/setting_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/ChangePassword.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/avatar_widget.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestDrop extends StatefulWidget {
  TestDrop({super.key});

  @override
  State<TestDrop> createState() => _TestDropState();
}

class _TestDropState extends State<TestDrop> {
  List<String> listitems = ["Xehi", "Xe4bnh", "XeBMW", "XeHonda", "XeMay"];
  String selectval = "Xehi";
  Map<String, dynamic> data1 = {"0": "Xe do1"};
  Map<String, dynamic> data2 = {"2": "Xe do2"};
  Map<String, dynamic> data3 = {"3": "Xe do3"};
  Map<String, dynamic> data4 = {"4": "Xe do4"};
  Map<String, dynamic> data5 = {"5": "Xe do5"};
  Map<String, dynamic> data6 = {"6": "Xe do6"};
  String data = 'ss';

  // String selectval = "United States of America";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Dropdown Button in Flutter"),
          backgroundColor: Colors.deepOrange,
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 80),
              alignment: Alignment.topCenter,
              child: DropdownButton<String>(
                value: selectval,
                onChanged: (value) {
                  setState(() {
                    selectval = value.toString();
                    data = value.toString();
                  });
                },
                items: listitems.map((itemone) {
                  return DropdownMenuItem(value: itemone, child: Text(itemone));
                }).toList(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Text(data1.values.toString()),
                    Text(data2.values.toString()),
                    Text(data3.values.toString()),
                  ],
                ),
                Column(
                  children: [
                    Text(data4.values.toString()),
                    Text(data5.values.toString()),
                    Text(data6.values.toString()),
                  ],
                )
              ],
            ),
            buildData(selectval)
          ],
        ));
  }

  buildData(String data) {
    switch (data) {
      case "Xehi":
        data = data1.values.toString();
        break;
      case "XeBMW":
        data = data2.values.toString();
        break;
      case "XeHonda":
        data = data3.values.toString();
        break;
      case "XeMay":
        data = data4.values.toString();
        break;
      case "Xe4bnh":
        data = data5.values.toString();
        break;
    }
    return Text(data);
  }
}

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  late AuthenticationBloc _authBloc;
  late String version;
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

  bool checkRegister = true;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initPackageInfo();
    _authBloc = context.read<AuthenticationBloc>();
    checkStatus();
  }

  Future<void> _initPackageInfo() async {
    version = "";
    PackageInfo.fromPlatform().then((packageInfo) {
      print('[DEVICE INFO] appName: ' + packageInfo.appName);
      print('[DEVICE INFO] packageName: ' + packageInfo.packageName);
      print('[DEVICE INFO] version: ' + packageInfo.version);
      print('[DEVICE INFO] buildNumber: ' + packageInfo.buildNumber);
      setState(() {
        version = packageInfo.version;
      });
    });
  }

  Future<void> removeToken() async {
    var data = User.fromJson(userMap);
    String deviceId = await _getId();
    _authBloc.add(AuthenticationLoggedOut());
    await FirebaseTokenRepository()
        .deleteToken(deviceId, data.data_user.agent_id);
    PreferenceUtils.remove('token');
    PreferenceUtils.remove('RegisterFailed');
    PreferenceUtils.remove('isTurnOn');
    PreferenceUtils.remove('titleTicketPin');
    PreferenceUtils.remove('idTicketPin');
    PreferenceUtils.remove('ticketId');
    PreferenceUtils.remove('showPin');
    PreferenceUtils.remove('deleteTicket');
    // PreferenceUtils.clear();

    print("delete token,isturnon,registerfailed");
  }

  // get UniqueDevice
  Future<String> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      IosDeviceInfo iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor ?? ""; // unique ID on iOS
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.id; // unique ID on Android
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
        appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            title: const Text(AppString.textSetting,
                style:
                    TextStyle(color: kWhiteColor, fontWeight: FontWeight.w500)),
            backgroundColor: kAppBar),
        body: _buildBody(context));
  }

  Widget info({required String value, required dynamic widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: widget, flex: 2)
        ],
      ),
    );
  }

  checkStatus() async {
    // print(
    //     "[STATUS] ${MifoneSdkFlutter.instance.getRegisteredState().toString()}");
    // if (MifoneSdkFlutter.instance.setRegistrationStateEventListener ) {
    //  if (TicketDetailCubit.isRegistered) {
    //   setState(() {
    //     checkRegister = true;
    //   });
    // } else {
    //   setState(() {
    //     checkRegister = false;
    //   });
    // }

    bool isTurnOn = PreferenceUtils.getBool('isTurnOn') ?? true;
    print('isTurnOn state: $isTurnOn');
    checkRegister = isTurnOn;
    print('checkRegister state: $isTurnOn');
    // }
  }

  Future<void> handleEvent(bool valueChange) async {
    if (valueChange == false) {
      MifoneSdkFlutter.instance.handleUnregistered();
      MifoneSdkFlutter.instance.setRegistrationStateEventListener((event) {
        print('event.state' + event.state.toString());
        if (event.state
            .toString()
            .contains('RegistrationStateEnum.UNREGISTERED')) {
          PreferenceUtils.setBool('isTurnOn', false);
          bool data = PreferenceUtils.getBool('isTurnOn') ?? true;
          print('data isTurnOn valueChangeisFalse $data');
        }
      });
    } else {
      PreferenceUtils.setBool('isTurnOn', true);
      bool data = PreferenceUtils.getBool('isTurnOn') ?? false;
      print('data isTurnOn valueChangeisTrue $data');
      String value = PreferenceUtils.getString('key-sip') ?? "fail";
      print('=string valuee' + value.toString());
      // String tokenPushing =
      //     PreferenceUtils.getString('key-tokenFirebase') ?? "11";
      getSIP(value, await getDeviceToken());
      const duration = Duration(seconds: 2);
      // Timer.periodic(duration, (timer) {
      // });
      // checkStatus();
    }
    print('Sự kiện không được xử lý.');
  }

  Future<String> getDeviceToken() async {
    //request user permission for push notification
    FirebaseMessaging.instance.requestPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String? deviceToken = await firebaseMessage.getToken();
    return (deviceToken == null) ? "" : deviceToken;
  }

  String? data;

  getSIP(String value, String tokenFirebase) async {
    print('\n=================================================\n');
    print(value);
    String platformDevice = await getPlatform();
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = '${decodedData['wss']}';
    String ext = decodedData['u'];
    setState(() {
      data = ext;
    });
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = platformDevice;
    String appId = 'mitek.midesk.omi.build';
    String token = tokenFirebase;
    String? deviceName = await _getDeviceName();
    MifoneSdkFlutter.instance.setConfigureAccount(sipProxy, port, ext, password,
        domain, deviceName!, platform, appId, token, true);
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

  Future getPlatform() async {
    if (Platform.isAndroid) {
      print("Platform Android");
      return "Android";
    } else if (Platform.isIOS) {
      print("Platform IOS");
      return "IOS";
    }
  }

  Widget _buildBody(BuildContext context) {
    var user = User.fromJson(userMap);

    String value = '-';
    if (user.departments.isEmpty) {
      value;
    }
    if (user.departments.isNotEmpty) {
      value = user.departments
          .map((e) => e.name)
          .toList()
          .reduce((value, element) => value + ',' + element);
    }

    DataUser userData = user.data_user;
    String name = '';

    if (userData.level.contains('groupadmin') == true) {
      name = 'Admin';
    } else {
      name = userData.level;
    }
    Size size = Size(80, 80);
    var checkimg = userData.avatar.isNotEmpty ? true : false;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    checkimg
                        ? Container(
                            padding:
                                const EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: CustomizeAvatar(
                              heigth: size.height,
                              width: size.width,
                              image: userData.avatar,
                            ))
                        : Padding(
                            padding:
                                const EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: Container(
                              width: size.width,
                              height: size.height,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                    image: AssetImage(
                                        'assets/images/userunknow.png'),
                                    fit: BoxFit.fill),
                              ),
                            )
// ; Image.asset(assets/images/userunknow.png
                            // 'assets/images/.png',
                            // height: 80,
                            // width: 80,
                            // ),
                            ),
                    info(
                        value: AppString.textName,
                        widget: Text(
                          userData.fullname,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )),
                    info(
                        value: AppString.textDepartment,
                        widget: Wrap(children: [Text(value)])),
                    info(value: AppString.textAccountType, widget: Text(name)),
                    info(
                        value: AppString.textRoles,
                        widget: Text('${user.roles.nameRoles.name}')),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // Đặt crossAxisAlignment thành CrossAxisAlignment.start
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: SizeExtension.sizeBox(260),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Extension",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      userData.extension == ""
                                          ? "Unknow"
                                          : userData.extension,
                                      style: const TextStyle(fontSize: 15),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              checkRegister ? "Connected" : "Failed",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Switch(
                              value: checkRegister,
                              onChanged: (value) async {
                                bool data =
                                    PreferenceUtils.getBool('RegisterFailed') ??
                                        true;
                                if (userData.extension.isEmpty ||
                                    data == false) {
                                  setState(() {
                                    checkRegister = true;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(AppString
                                                .checkCallRegisterFailed),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor: Colors.red));
                                  });
                                  Future.delayed(const Duration(seconds: 1),
                                      () {
                                    setState(() {
                                      checkRegister = false;
                                    });
                                  });
                                } else {
                                  setState(() {
                                    checkRegister = value;
                                  });
                                  handleEvent(checkRegister);
                                }
                              },
                              inactiveTrackColor:
                                  checkRegister ? Colors.green : Colors.grey,
                              activeTrackColor:
                                  checkRegister ? Colors.green : Colors.grey,
                              activeColor:
                                  checkRegister ? Colors.white : Colors.white,
                            )
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(
                  thickness: 1.5,
                ),
                const SizedBox(
                  height: 20.0,
                ),
                Container(
                  alignment: Alignment.topRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        child: buildTextPassword(
                            data: AppString.btnChangePassword),
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BlocProvider(
                                  create: (context) =>
                                      SettingCubit(SettingRepo()),
                                  child: ChangePasswordScreen(),
                                ),
                              ));
                        },
                      ),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: const StadiumBorder(),
                            primary: kGreenColor,
                          ),
                          onPressed: () async {
                            await removeToken();
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5),
                            child: Text(
                              AppString.btnLogout,
                              style: TextStyle(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w500),
                            ),
                          )),
                      // TextButton(
                      //   onPressed: () {
                      //     Navigator.push(context, MaterialPageRoute(
                      //       builder: (context) {
                      //         return TestDrop();
                      //       },
                      //     ));
                      //   },
                      //   child: Text('DropDown'),
                      // )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: Container()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    'MiDesk',
                    style: TextStyle(
                        fontSize: textHeader,
                        color: kGreenColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    AppString.textPowerby,
                    textAlign: TextAlign.start,
                    style: TextStyle(color: k9E9E9E),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                        text: TextSpan(children: <TextSpan>[
                      const TextSpan(
                          text: AppString.textVersion,
                          style: TextStyle(color: kBlackColor)),
                      TextSpan(
                          text: "$version",
                          style: const TextStyle(color: kBlackColor))
                    ])),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                            onPressed: () {
                              _handleURLButtonPress(
                                  context,
                                  AppString.urlTextPrivacy,
                                  AppString.textPrivacy);
                            },
                            child: const Text(
                              AppString.textPrivacy,
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  color: kBlueColor,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline),
                            )),
                        const Text('|'),
                        TextButton(
                            onPressed: () {
                              _handleURLButtonPress(context,
                                  AppString.urlTextTerms, AppString.textTerms);
                            },
                            child: const Text(
                              AppString.textTerms,
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  color: kBlueColor,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline),
                            ))
                      ],
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  void _handleURLButtonPress(BuildContext context, String url, String title) {
    Navigator.pushNamed(context, RoutePaths.screen_webView,
        arguments: ArgWebView(url, title));
  }

  Widget buildTextPassword({required String data}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Text(
        data.toString(),
        style: const TextStyle(
            color: Color.fromARGB(255, 93, 153, 95),
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
