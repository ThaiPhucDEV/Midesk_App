// ignore_for_file: library_private_types_in_public_api, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_settings_ui/flutter_settings_ui.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen({Key? key}) : super(key: key);
  @override
  _LanguagesScreenState createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  int languageIndex = 0;

  @override
  void initState() {
    getLocale().then((value) => {
          print(value),
          if (value.toString().contains("vi"))
            {changeState(1)}
          else
            {changeState(0)}
        });
    print("CHECK LANGUAGE:  ${getLocale().then((value) => print(value))}");
    super.initState();
  }

  void changeState(int code) {
    setState(() {
      languageIndex = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kThemeApp,
        centerTitle: true,
        title: Text(translation(context).language),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SettingsList(
        sections: [
          SettingsSection(tiles: [
            SettingsTile(
              title: "🇬🇧   English",
              trailing: trailingWidget(0),
              onPressed: (BuildContext context) {
                changeLanguages(0, "en");
              },
            ),
            SettingsTile(
              title: "🇻🇳   Việt Nam",
              trailing: trailingWidget(1),
              onPressed: (BuildContext context) {
                changeLanguages(1, "vi");
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget trailingWidget(int index) {
    return (languageIndex == index)
        ? const Icon(Icons.check, color: Colors.blue)
        : const Icon(null);
  }

  void changeLanguages(int index, String selectedCountry) {
    setState(() {
      languageIndex = index;
    });
    changeLanguage(context, selectedCountry);
  }
}
