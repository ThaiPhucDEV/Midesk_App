import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_settings_ui/flutter_settings_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/utils/common.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../../../../../components/text_customize.dart';
import '../../../../../../model/user/user_locator.dart';
import '../../../../../../service/service_location.dart';

class SettingsScreenDetail extends StatefulWidget {
  const SettingsScreenDetail({Key? key}) : super(key: key);
  @override
  _SettingsScreenDetailState createState() => _SettingsScreenDetailState();
}

class _SettingsScreenDetailState extends State<SettingsScreenDetail> {
  bool lockInBackground = true;
  bool notificationsEnabled = true;

  String? deviceToken = PreferenceUtils.getString('key-tokenFirebase');

  String language = "English";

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
    setState(() {});
    setState(() {
      notificationsEnabled = PreferenceUtils.getBool("key-PushNotification")!;
    });
    _checkLanguageDefauls();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    print("didChangeDependencies");
    _checkLanguageDefauls();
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

  void _changeSettings(String name) {
    setState(() {
      language = name;
    });
  }

  void _handleNotificationEnable() async {
    var data = User.fromJson(locator.get<UserLocator>().getUserMap());
    String platformDevice = await Common().getPlatform();
    String? deviceId = await Common().getId();
    String? deviceName = await Common().getDeviceName();
    if (!notificationsEnabled) {
      FirebaseTokenRepository()
          .deleteToken(deviceId!, data.data_user.agent_id)
          .then((value) => {
                print("[DELETE TOKEN FIREBASE]  ${value.toString()}"),
                setState(() {
                  notificationsEnabled = false;
                }),
              });
      print('DELETE');
    } else {
      await FirebaseTokenRepository()
          .insertToken(deviceToken!, platformDevice, deviceId!, deviceName!,
              data.data_user.agent_id, data.data_user.extension)
          .then((value) => {
                print("[PUSH TOKEN TO SERVER]  ${value.toString()}"),
                setState(() {
                  notificationsEnabled = true;
                })
              });
      print('INSERT');
    }
    PreferenceUtils.setBool("key-PushNotification", notificationsEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_backspace_rounded),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(translation(context).advanced_setting,
              // translation(context).setting,
              style: TextStyleCustom.dynamicLightTextStyle(
                  textColor: kWhiteColor,
                  fontSize: 20.0,
                  fontWeight: FontWeight.w500)),
          centerTitle: true,
        ),
        body: buildSettingsList());
  }

  Widget buildSettingsList() {
    return SettingsList(sections: [
      SettingsSection(
          title: translation(context).settings,
          titlePadding: const EdgeInsets.only(top: 10, left: 10),
          tiles: [
            SettingsTile(
                title: translation(context).language,
                subtitle: language,
                leading: const Icon(FontAwesomeIcons.language),
                onPressed: (context) {
                  // Navigator.push(
                  //   context,
                  //   CupertinoPageRoute(
                  //     builder: (context) => const LanguagesScreen(),
                  //   ),
                  // );
                  showDialog(
                    builder: (context) {
                      return Dialog(
                          shape: const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20.0))),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                                decoration: const BoxDecoration(
                                    color: kAppBar,
                                    borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20.0),
                                        topRight: Radius.circular(20.0))),
                                alignment: Alignment.center,
                                height: 50.0,
                                child: Text(translation(context).selectLanguage,
                                    style: const TextStyle(
                                        fontSize: 18.0,
                                        color: kWhiteColor,
                                        fontWeight: FontWeight.bold))),
                            Container(
                                decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(20.0))),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      buildFlagItem(
                                          context: context,
                                          onTap: () {
                                            changeLanguages(0, "en");
                                            Navigator.pop(context);
                                          },
                                          country: '🇬🇧   English',
                                          trailing: 0),
                                      Container(
                                          height: 1.0, color: Colors.grey[350]),
                                      buildFlagItem(
                                          context: context,
                                          onTap: () {
                                            changeLanguages(1, "vi");
                                            Navigator.pop(context);
                                          },
                                          country: '🇻🇳   Việt Nam',
                                          trailing: 1)
                                    ]))
                          ]));
                    },
                    context: context,
                  );
                })
            // SettingsTile(
            //   title: 'Environment',
            //   subtitle: kReleaseMode ? "Production" : 'UAT',
            //   leading: const Icon(Icons.cloud_queue),
            // ),
          ])
      // SettingsSection(
      //   title: 'Security',
      //   tiles: [
      //     SettingsTile.switchTile(
      //       title: 'Dark Mode',
      //       subtitle: 'Additions include a dark mode',
      //       leading: const Icon(Icons.dark_mode),
      //       onToggle: (bool value) {},
      //       enabled: false,
      //       switchValue: false,
      //     ),
      //     if (Platform.isIOS) ...[
      //       SettingsTile.switchTile(
      //         title: 'Use Face ID',
      //         subtitle: 'Allow application to access stored Face IDs.',
      //         leading: const Icon(Icons.filter_center_focus_outlined),
      //         onToggle: (bool value) {},
      //         switchValue: false,
      //         enabled: false,
      //       ),
      //     ],
      //     if (Platform.isAndroid) ...[
      //       SettingsTile.switchTile(
      //         title: 'Use fingerprint',
      //         subtitle: 'Allow application to access stored fingerprint IDs.',
      //         leading: const Icon(Icons.fingerprint),
      //         onToggle: (bool value) {},
      //         switchValue: false,
      //       ),
      //     ],
      //     SettingsTile.switchTile(
      //       title: 'Enable Notifications',
      //       subtitle: 'Notifications to apps, ticket and messages',
      //       leading: const Icon(Icons.notifications_active),
      //       switchValue: notificationsEnabled,
      //       onToggle: (value) {
      //         notificationsEnabled = value;
      //         _handleNotificationEnable();
      //       },
      //     ),
      //   ],
      // ),
      // SettingsSection(
      //   title: 'Misc',
      //   tiles: [
      //     SettingsTile(
      //         title: 'Terms of Service', leading: Icon(Icons.description)),
      //     SettingsTile(
      //         title: 'Open source licenses',
      //         leading: Icon(Icons.collections_bookmark)),
      //   ],
      // ),
      // CustomSection(
      //   child: Column(
      //     children: [
      //       Padding(
      //         padding: const EdgeInsets.only(top: 22, bottom: 8),
      //         child: Image.asset(
      //           'assets/settings.png',
      //           height: 50,
      //           width: 50,
      //           color: const Color(0xFF777777),
      //         ),
      //       ),
      //       const Text(
      //         'Version: 2.4.0 (287)',
      //         style: TextStyle(color: Color(0xFF777777)),
      //       ),
      //     ],
      //   ),
      // ),
    ]);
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

  Widget trailingWidget(int index) {
    return (languageIndex == index)
        ? const Icon(Icons.check, color: Colors.blue)
        : const Icon(null);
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
}
