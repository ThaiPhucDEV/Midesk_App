import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:package_info/package_info.dart';

import '../../../../model/user/User.dart';
import '../../../../utils/app_string.dart';
import '../../../navigation/Argument/agrument.dart';
import '../ticket/component/avatar_widget.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  late AuthenticationBloc _authBloc;
  PackageInfo _packageInfo = PackageInfo(
    appName: 'Unknown',
    packageName: 'Unknown',
    version: 'Unknown',
    buildNumber: 'Unknown',
  );
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _initPackageInfo();

    _authBloc = context.read<AuthenticationBloc>();
  }

  Future<void> _initPackageInfo() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  void removeToken() async {
    var data = User.fromJson(userMap);
    String? deviceId = await _getId();
    FirebaseTokenRepository()
        .deleteToken(deviceId!, data.data_user.agent_id)
        .then((value) => {
              print("###### PRINT SUCCSESSFULLY DELETE TOKEN TO SERVER ######"),
              print(value),
              BlocProvider.of<AuthenticationBloc>(context)
                  .add(AuthenticationLoggedOut()),
              DioHttpProvider().performLogout(),
              PreferenceUtils.remove("profile"),
              print("#########################################")
            });
    _authBloc.add(AuthenticationLoggedOut());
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
      return androidDeviceInfo.androidId; // unique ID on Android
    }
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

  Widget info({required String value1, required dynamic widget}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value1,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: widget,
            flex: 2,
          )
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    PreferenceUtils.init();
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
    var checkimg = user.data_user.avatar.isNotEmpty ? true : false;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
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
                            padding: EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: itemAvatar(
                              heigth: 80,
                              width: 80,
                              image: user.data_user.avatar,
                            ))
                        : Padding(
                            padding:
                                const EdgeInsets.only(top: 8.0, bottom: 15.0),
                            child: itemAvatar(
                              heigth: 80,
                              width: 80,
                              // Image.asset('assets/images/userunknow.png')
                              image:
                                  'https://dev2022.midesk.vn/upload/images/userthumb/no_user_photo-v1.jpg',
                            ),
                          ),
                    info(
                        value1: AppString.textName,
                        widget: Text(
                          user.data_user.fullname,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        )),
                    // user.departments.length == 1 || user.departments.isEmpty
                    // info(
                    //     value1: AppString.textDepartment,
                    //     widget: Wrap(children: [
                    //       for (var item in dataDepartment) Text(item)
                    //     ])),
                    info(
                        value1: AppString.textDepartment,
                        widget: Wrap(children: [Text(value)])),
                    // : info(
                    //     value1: AppString.textDepartment,
                    //     widget: Wrap(children: [Text(depart)])),
                    info(
                        value1: AppString.textAccountType,
                        widget: Text(user.data_user.level)),
                    info(
                        value1: AppString.textRoles,
                        widget: Text('${user.roles.nameRoles.name}')),
                    info(
                        value1: AppString.textExtension,
                        widget: Text(user.data_user.extension)),
                  ],
                ),
                const SizedBox(
                  height: 8.0,
                ),
                const Divider(
                  thickness: 1.5,
                ),
                Container(
                  alignment: Alignment.topRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // text(data: AppString.btnChangePassword),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: StadiumBorder(),
                            // side: BorderSide(color: Colors.black, width: 0.6),
                            primary: kGreenColor,
                          ),
                          onPressed: () {
                            removeToken();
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
                    AppString.textMidesk,
                    style: TextStyle(
                        fontSize: textHeader,
                        color: kGreenColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Align(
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
                      TextSpan(
                          text: AppString.textVersion,
                          style: TextStyle(color: kBlackColor)),
                      TextSpan(
                          text: _packageInfo.version,
                          style: TextStyle(color: kBlackColor))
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
                            child: Text(
                              AppString.textPrivacy,
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  color: kBlueColor,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline),
                            )),
                        Text('|'),
                        TextButton(
                            onPressed: () {
                              _handleURLButtonPress(context,
                                  AppString.urlTextTerms, AppString.textTerms);
                            },
                            child: Text(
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

  Padding text({required String data}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Text(
        data.toString(),
        style: TextStyle(
            color: Color.fromARGB(255, 93, 153, 95),
            fontWeight: FontWeight.w600),
      ),
    );
  }
}
