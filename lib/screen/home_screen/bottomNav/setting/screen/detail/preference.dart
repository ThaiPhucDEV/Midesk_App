import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_settings_ui/flutter_settings_ui.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/detail/choose_languages.dart';
import 'package:midesk/utils/common.dart';
import 'package:midesk/utils/preference_utils.dart';

class SettingsScreenDetail extends StatefulWidget {
  const SettingsScreenDetail({Key? key}) : super(key: key);
  @override
  _SettingsScreenDetailState createState() => _SettingsScreenDetailState();
}

class _SettingsScreenDetailState extends State<SettingsScreenDetail> {
  bool lockInBackground = true;
  bool notificationsEnabled = true;

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  String? deviceToken = PreferenceUtils.getString('key-tokenFirebase');

  String language = "English";

  Locale _selectedLocale = const Locale('en');

  @override
  void initState() {
    setState(() {});
    setState(() {
      notificationsEnabled = PreferenceUtils.getBool("key-PushNotification")!;
    });
    _checkLanguageDefauls();
    super.initState();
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
    var data = User.fromJson(userMap);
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
        backgroundColor: kAppBar,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_backspace_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Setting',
          // translation(context).setting,
          style: const TextStyle(fontSize: 14.0),
        ),
        centerTitle: true,
      ),
      body: buildSettingsList(),
    );
  }

  Widget buildSettingsList() {
    return SettingsList(
      sections: [
        SettingsSection(
          title: 'Common',
          tiles: [
            SettingsTile(
              title: 'Language',
              subtitle: language,
              leading: const Icon(Icons.language),
              onPressed: (context) async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LanguagesScreen(),
                  ),
                );
                if (result != null) {
                  setState(() {
                    language = result;
                  });
                }
              },
            ),
            SettingsTile(
              title: 'Environment',
              subtitle: kReleaseMode ? "Production" : 'UAT',
              leading: const Icon(Icons.cloud_queue),
            ),
          ],
        ),
        SettingsSection(
          title: 'Security',
          tiles: [
            SettingsTile.switchTile(
              title: 'Dark Mode',
              subtitle: 'Additions include a dark mode',
              leading: const Icon(Icons.dark_mode),
              onToggle: (bool value) {},
              enabled: false,
              switchValue: false,
            ),
            if (Platform.isIOS) ...[
              SettingsTile.switchTile(
                title: 'Use Face ID',
                subtitle: 'Allow application to access stored Face IDs.',
                leading: const Icon(Icons.filter_center_focus_outlined),
                onToggle: (bool value) {},
                switchValue: false,
                enabled: false,
              ),
            ],
            if (Platform.isAndroid) ...[
              SettingsTile.switchTile(
                title: 'Use fingerprint',
                subtitle: 'Allow application to access stored fingerprint IDs.',
                leading: const Icon(Icons.fingerprint),
                onToggle: (bool value) {},
                switchValue: false,
              ),
            ],
            SettingsTile.switchTile(
              title: 'Enable Notifications',
              subtitle: 'Notifications to apps, ticket and messages',
              leading: const Icon(Icons.notifications_active),
              switchValue: notificationsEnabled,
              onToggle: (value) {
                notificationsEnabled = value;
                _handleNotificationEnable();
              },
            ),
          ],
        ),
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
      ],
    );
  }
}
