// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print, sort_child_properties_last, unnecessary_string_interpolations, use_build_context_synchronously, avoid_unnecessary_containers

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/respository/setting_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/ChangePassword.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/avatar_widget.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import 'advanced_setting/menu_setting.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String version = '';
  String? valueSip = '';
  String? userExtension = '';
  bool checkRegister = false;
  Timer? _timer;

  late int languageIndex;

  @override
  void initState() {
    getLocale().then((value) {
      if (value.languageCode == 'vi') {
        languageIndex = 1;
      } else {
        languageIndex = 0;
      }
    });
    // setState(() {});
    // setState(() {
    //   notificationsEnabled = PreferenceUtils.getBool("key-PushNotification")!;
    // });
    _checkLanguageDefauls();
    super.initState();
    // TODO: implement initState
    super.initState();
    _initPackageInfo();
    checkStatus();
    print('HOME SCREEN STATE:  ${MifoneService.instance.getStateRegistered()}');
  }

  // bool notificationsEnabled = true;
  String language = "English";

  void _changeSettings(String name) {
    setState(() {
      language = name;
    });
  }

  void _checkLanguageDefauls() {
    getLocale().then((value) => {
          print(value),
          if (value.toString().contains("vi"))
            {
              _changeSettings("Việt Nam"),
            }
          else
            {_changeSettings("English")}
        });
  }

  @override
  void dispose() {
    // Cancel the timer
    _timer?.cancel();
    SocketChat().dispose();
    super.dispose();
  }

  Future<void> _initPackageInfo() async {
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

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> snackBarWidget(
      {required String data, Color color = Colors.redAccent}) {
    return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: color,
        // padding: EdgeInsets.all(4.0),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        content: color == kThemeApp
            ? Row(children: [
                LottieBuilder.asset(
                  'assets/lottie/checked.json',
                  animate: true,
                  width: 30.0,
                  height: 30.0,
                ),
                Flexible(
                    child: Text(data, style: const TextStyle(fontSize: 12.0)))
              ])
            : Container(
                alignment: Alignment.center,
                child: Text(data, style: const TextStyle(fontSize: 12.0)))));
  }

  void changeLanguages(int index, String selectedCountry) {
    String language = '';
    if (index == 1) {
      language = "Việt Nam".toUpperCase();
    } else {
      language = "English".toUpperCase();
    }
    if (index != languageIndex) {
      setState(() {
        languageIndex = index;
        snackBarWidget(
            data: translation(context).notifiChangeLanguage(language),
            color: kThemeApp);
      });
      changeLanguage(context, selectedCountry);
    } else {
      snackBarWidget(data: translation(context).notifiLanguage(language));
    }
  }

  Future<void> removeToken() async {
    var data = User.fromJson(locator.get<UserLocator>().getUserMap());
    String deviceId = await _getId();
    FirebaseTokenRepository()
        .deleteToken(deviceId, data.data_user.agent_id)
        .then((value) => {
              print("[DELETE TOKEN FIREBASE]  ${value.toString()}"),
              BlocProvider.of<AuthenticationBloc>(context)
                  .add(AuthenticationLoggedOut()),
              print("#########################################"),
            });
    //BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationLoggedOut());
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
            title: Text(translation(context).settings,
                style: const TextStyle(
                    color: kWhiteColor, fontWeight: FontWeight.w500))),
        body: _buildBody(context));
  }

  Widget inforWidget({required String value1, required dynamic widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Text(value1,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(child: widget, flex: 2)
        ],
      ),
    );
  }

  checkStatus() async {
    valueSip = PreferenceUtils.getString('key-sip');
    print(
        "STATUS::  ${MifoneService.instance.getStateRegistered().toString()}");
    if (valueSip != null) {
      String parseData = DecryptionUtil.DecryptAES(valueSip!);
      Map<String, dynamic> decodedData = jsonDecode(parseData);
      userExtension = decodedData['u'] ?? 'Unknown';
      if (!(MifoneService.instance
              .getStateRegistered()
              .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
          MifoneService.instance
              .getStateRegistered()
              .contains("RegistrationStateEnum.NONE") ||
          MifoneService.instance
              .getStateRegistered()
              .contains("RegistrationStateEnum.UNREGISTERED"))) {
        if (mounted) {
          setState(() {
            checkRegister = true;
          });
        }
      }
    } else {
      checkRegister = false;
      valueSip = null;
    }
  }

  void handleEvent() {
    if (!checkRegister) {
      MifoneService.instance.unregister();

      setState(() {
        checkRegister = false;
      });
    } else {
      String? tokenPushing = PreferenceUtils.getString('key-tokenDevice');
      if (valueSip == null) {
        Fluttertoast.showToast(
          msg: "User has no credentials to connect! Please check again!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: const Color.fromARGB(255, 109, 109, 109),
          textColor: Colors.white,
          fontSize: 16.0,
        );
        setState(() {
          checkRegister = false;
        });
      } else {
        getSIP(valueSip!, "");
        const duration = Duration(seconds: 1);
        _timer = Timer.periodic(duration, (timer) {
          checkStatus();
        });
      }
    }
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
    String token = "null";
    String? deviceName = await _getDeviceName();
    MifoneService.instance.configSettings(
        sipProxy: sipProxy,
        port: port,
        ext: ext,
        password: password,
        domain: domain,
        deviceName: deviceName!,
        isPush: false,
        platform: platform,
        appId: appId,
        token: token);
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

  Widget trailingWidget(int index) {
    return (languageIndex == index)
        ? const Icon(Icons.check, color: Colors.blue)
        : const Icon(null);
  }

  Widget buildFlagItem(
      {required BuildContext context,
      required Function onTap,
      required String country,
      required int trailing}) {
    return InkWell(
        onTap: () => onTap(),
        child: ListTile(
            trailing: trailingWidget(trailing),
            title: Row(children: [Text(country)])));
  }

  Widget _buildBody(BuildContext context) {
    var user = User.fromJson(locator.get<UserLocator>().getUserMap());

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
    var checkimg = userData.avatar.isNotEmpty ? true : false;
    String name = '';

    if (userData.level.contains('groupadmin') == true) {
      name = 'Admin';
    } else {
      name = userData.level;
    }

    return Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(children: [
                          checkimg
                              ? Container(
                                  padding: const EdgeInsets.only(
                                      top: 8.0, bottom: 15.0),
                                  child: CustomizeAvatar(
                                    heigth: 80,
                                    width: 80,
                                    image: userData.avatar,
                                  ))
                              : Padding(
                                  padding: const EdgeInsets.only(
                                      top: 8.0, bottom: 15.0),
                                  child: CustomizeAvatar(
                                    heigth: 80,
                                    width: 80,
                                    image:
                                        'https://cdn-icons-png.flaticon.com/512/3607/3607444.png',
                                  ),
                                ),
                          inforWidget(
                              value1: translation(context).namest,
                              widget: Text(
                                userData.fullname,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              )),
                          inforWidget(
                              value1: translation(context).departmentst,
                              widget: Wrap(children: [Text(value)])),
                          inforWidget(
                              value1: translation(context).accountTypest,
                              widget: Text(name)),
                          inforWidget(
                              value1: translation(context).rolesst,
                              widget: Text('${user.roles.nameRoles.name}')),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    // Đặt crossAxisAlignment thành CrossAxisAlignment.start
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                          width: SizeExtension.sizeBox(260),
                                          child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                    child: Text(
                                                      translation(context)
                                                          .extensionst,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500),
                                                    ),
                                                    flex: 2),
                                                Expanded(
                                                    child: Text(
                                                        // checkRegister
                                                        //     ? '${userData.extension}'
                                                        //     : "Unkown",
                                                        userExtension!.isEmpty
                                                            ? "Unknown"
                                                            : "$userExtension",
                                                        style: const TextStyle(
                                                            fontSize: 15)),
                                                    flex: 2)
                                              ])),
                                      const SizedBox(height: 5.0),
                                      Text(
                                          checkRegister
                                              ? translation(context).onlinest
                                              : translation(context).offlinest,
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.grey))
                                    ]),
                                Column(children: [
                                  Switch(
                                      value: checkRegister,
                                      onChanged: (value) {
                                        checkRegister = value;
                                        handleEvent();
                                      },
                                      inactiveTrackColor: checkRegister
                                          ? Colors.green
                                          : Colors.grey,
                                      activeTrackColor: checkRegister
                                          ? Colors.green
                                          : Colors.grey,
                                      activeColor: checkRegister
                                          ? Colors.white
                                          : Colors.white)
                                ])
                              ])
                        ]),
                        const Divider(thickness: 1.5),
                        const SizedBox(height: 20.0),
                        Text(translation(context).settings,
                            style: const TextStyle(fontWeight: FontWeight.w500))
                      ])),
              Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                  // padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                      // color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20.0)),
                  alignment: Alignment.centerLeft,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          // borderRadius:
                          //     const BorderRadius.all(Radius.circular(5.0)),
                          onTap: () => {
                            showDialog(
                              builder: (context) {
                                return Dialog(
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(20.0))),
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                              decoration: const BoxDecoration(
                                                  color: kAppBar,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  20.0),
                                                          topRight:
                                                              Radius.circular(
                                                                  20.0))),
                                              alignment: Alignment.center,
                                              height: 50.0,
                                              child: Text(
                                                  translation(context)
                                                      .selectLanguage,
                                                  style: const TextStyle(
                                                      fontSize: 18.0,
                                                      color: kWhiteColor,
                                                      fontWeight:
                                                          FontWeight.bold))),
                                          Container(
                                              decoration: const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              20.0))),
                                              child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    buildFlagItem(
                                                        context: context,
                                                        onTap: () {
                                                          changeLanguages(
                                                              0, "en");
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        country:
                                                            '🇬🇧   English',
                                                        trailing: 0),
                                                    Container(
                                                        height: 1.0,
                                                        color:
                                                            Colors.grey[350]),
                                                    buildFlagItem(
                                                        context: context,
                                                        onTap: () {
                                                          changeLanguages(
                                                              1, "vi");
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        country:
                                                            '🇻🇳   Việt Nam',
                                                        trailing: 1)
                                                  ]))
                                        ]));
                              },
                              context: context,
                            )

                            // Navigator.of(context).push(CupertinoPageRoute(
                            //   builder: (_) => const SettingsScreenDetail(),
                            // )),
                          },
                          child: buildButton(
                              icon: FontAwesomeIcons.globe,
                              data: "\t" + translation(context).language),
                        ),
                        GestureDetector(
                            // borderRadius:
                            //     const BorderRadius.all(Radius.circular(5.0)),
                            child: buildButton(
                                icon: FontAwesomeIcons.lock,
                                data: "\t" + translation(context).password),
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => BlocProvider(
                                          create: (context) =>
                                              SettingCubit(SettingRepo()),
                                          child:
                                              const ChangePasswordScreen())));
                            })
                      ])),
              Container(
                padding: const EdgeInsets.only(right: 8.0),
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0)),
                        backgroundColor: Colors.red[400]),
                    onPressed: () async {
                      await removeToken();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: Text(
                        translation(context).logout,
                        style: const TextStyle(
                            color: kWhiteColor, fontWeight: FontWeight.w500),
                      ),
                    )),
              ),
              Expanded(child: Container()),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'MiDesk',
                        style: TextStyle(
                            fontSize: textHeader,
                            color: Colors.black54,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        alignment: Alignment.topLeft,
                        child: Text(translation(context).poweredBy,
                            textAlign: TextAlign.start,
                            style: const TextStyle(color: k9E9E9E))),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                              overflow: TextOverflow.clip,
                              text: TextSpan(children: <TextSpan>[
                                TextSpan(
                                    text: translation(context).version,
                                    style: const TextStyle(
                                        color: kBlackColor, fontSize: 14)),
                                TextSpan(
                                    text: "$version",
                                    style: const TextStyle(color: kBlackColor))
                              ])),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                    onTap: () {
                                      _handleURLButtonPress(
                                          context,
                                          AppString.urlTextPrivacy,
                                          AppString.textPrivacy);
                                    },
                                    child: Text(
                                      translation(context).privacy,
                                      overflow: TextOverflow.visible,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.normal,
                                          color: kBlueColor,
                                          fontSize: 12,
                                          decoration: TextDecoration.underline),
                                    )),
                                const Text(' | '),
                                GestureDetector(
                                    onTap: () {
                                      _handleURLButtonPress(
                                          context,
                                          AppString.urlTextTerms,
                                          AppString.textTerms);
                                    },
                                    child: SizedBox(
                                      child: Text(translation(context).terms,
                                          overflow: TextOverflow.visible,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.normal,
                                              color: kBlueColor,
                                              fontSize: 12,
                                              decoration:
                                                  TextDecoration.underline)),
                                    ))
                              ])
                        ])
                  ]))
            ]));
  }

  void _handleURLButtonPress(BuildContext context, String url, String title) {
    Navigator.pushNamed(context, RoutePaths.screen_webView,
        arguments: ArgWebView(url, title));
  }

  Widget buildButton({required String data, IconData icon = Icons.abc}) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 15.0),
        child: Row(children: [
          Icon(icon, size: 14, color: Colors.black54),
          const SizedBox(width: 5.0),
          Text(data,
              style: const TextStyle(
                  color: Color.fromARGB(255, 93, 153, 95),
                  fontWeight: FontWeight.w500))
        ]));
  }
}
