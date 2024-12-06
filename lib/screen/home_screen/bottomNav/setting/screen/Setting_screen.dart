// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print, sort_child_properties_last, unnecessary_string_interpolations, use_build_context_synchronously, avoid_unnecessary_containers

import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_cubit.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_state.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/repositories/firebase_push_token.dart';
import 'package:midesk/repositories/setting_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/ChangePassword.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_event/ScreenEvent.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_order.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/avatar_widget.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_detail.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:midesk/utils/action/app_dialog.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:midesk/utils/validator/custom_validator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../bloc/chat_bloc/chat_cubit.dart';
import '../../../../../bloc/home/home_state.dart';
import '../../../../../bloc/order/order_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../model/call/sip_info.dart';
import '../../../../../service/libs/dart_sip/src/mifone_helper.dart';
import '../../../../../utils/aes_cruypto.dart';
import '../../../../../utils/components/snackCustom.dart';
import '../chartScreen/chart_screen.dart';

class SettingScreen extends StatefulWidget {
  SettingScreen({Key? key, required this.scrollController}) : super(key: key);
  ScrollController scrollController;
  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> with SipListener {
  String version = '';
  String? valueSip = '';
  String? userExtension = '';
  bool checkRegister = false;
  bool canAutoLaunch = false;
  Timer? _timer;
  late SettingCubit cubit;
  late NotificationCubit cubit2;
  final formKey = GlobalKey<FormState>();
  late int languageIndex;

  @override
  void onRegistrationStateChanged(RegistrationStateEnum state) {
    // TODO: implement onRegistrationStateChanged
    super.onRegistrationStateChanged(state);
    if (mounted) {
      setState(() {
        checkRegister = state == RegistrationStateEnum.REGISTERED;
      });
    }
  }

  Future<bool> checkLaunchApp({bool isFromSettingApp = false}) async {
    bool isGranted = await Permission.systemAlertWindow.isGranted;
    if (isGranted) {
      canAutoLaunch =
          PreferenceUtils.getBool(PrefKey.isAllowLaunchApp) ?? false;
      if (isFromSettingApp) {
        setState(() {});
      }
    } else {
      setState(() {
        canAutoLaunch = false;
      });
    }
    return canAutoLaunch;
  }

  @override
  void initState() {
    if (Platform.isAndroid) checkLaunchApp();
    SipCubit.addSipObserve(this);
    checkRegister = SipCubit.instance.helper.registered;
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
    _checkLanguageDefauls(); // TODO: implement initState
    super.initState();
    cubit = context.read<SettingCubit>();
    cubit2 = context.read<NotificationCubit>();
    _initPackageInfo();
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    // setStateinitsate(() {});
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

  dynamic snackBarWidget(
      {required String data, Color color = Colors.redAccent}) {
    return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: color,
        // padding: EdgeInsets.all(4.0),
        behavior: SnackBarBehavior.floating,
        padding: color == kThemeApp
            ? const EdgeInsets.all(4.0)
            : const EdgeInsets.all(12.0),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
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
                alignment: Alignment.centerLeft,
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
    // case 1: remove token -> logout
    if (MyApp.network == NetworkStatus.connect) {
      FirebaseMessaging.instance
          .unsubscribeFromTopic('midesk-uat_2')
          .then((value) {
        print('Đã cancel đăng ký vào topic "chat"');
      }).catchError((e) {
        print('Lỗi khi cancel đăng ký vào topic: $e');
      });
      FirebaseTokenRepository()
          .deleteToken(deviceId, data.data_user.agent_id)
          .whenComplete(() {
        BlocProvider.of<TicketsCubit>(context).closeSocketChat();
        //case 2 : no remove token and logout
        BlocProvider.of<AuthenticationBloc>(context)
            .add(AuthenticationLoggedOut());
        BlocProvider.of<TicketsCubit>(context).resetState();
        BlocProvider.of<ChatCubit>(context).resetState();
        // print("[DELETE TOKEN FIREBASE]  ${value.toString()}"),
        print("####==deleteToken==######");
      }).then((value) {
        //case 2 : no remove token and logout
        // BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationLoggedOut());
        // BlocProvider.of<TicketsCubit>(context).resetState();
        // BlocProvider.of<ChatCubit>(context).resetState();
        // BlocProvider.of<ChatCubit>(context).isLoadedData = false;
      });
    } else {
      FunctionCommon().dialogHandleByStatusCode('noInternet', 'noInternet', () {
        Navigator.pop(context);
      });
    }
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

  var key = Key;

  @override
  Widget build(BuildContext context) {
    SizeScreen().init(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
          appBar: AppBar(
              elevation: 0,
              centerTitle: true,
              title: Text(translation(context).settings,
                  style: const TextStyle(
                      color: kWhiteColor, fontWeight: FontWeight.w500))),
          body: Column(
            children: [
              Material(
                  color: Colors.grey[200],
                  child: TabBar(
                      indicatorColor: kThemeApp,
                      labelColor: Colors.black,
                      tabs: [
                        Container(
                            alignment: Alignment.center,
                            height: 40,
                            child: Text(translation(context).account,
                                style: const TextStyle(fontSize: 13.0))),
                        Container(
                            alignment: Alignment.center,
                            height: 40,
                            child: Text(translation(context).report,
                                style: const TextStyle(fontSize: 13.0)))
                      ])),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildBody(context),
                    const ChartScreenMain()
                  ], //ChartScreenMain()//CustomScreen(dataChart) //ChartScreenMain
                  // children: [_buildBody(context), LegendDefault(listColor: [],listData: [],)], //ChartScreenMain()//CustomScreen(dataChart) //ChartScreenMain
                ),
              ),
            ],
          )),
    ); //_buildBody(context)
  }

  Widget disConnect() {
    return const Center(
        child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.wifi_off, size: 50.0),
        Text('Internet connection lost!'),
        Text('Check your connection and try again!'),
      ],
    ));
  }

  Widget informationWidget({required String title, required dynamic widget}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: SizeScreen.screenWidth! * 0.25,
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
          const SizedBox(width: 15.0),
          SizedBox(child: widget, width: 190)
        ]));
  }

  void handleEvent(bool value) {
    if (!value) {
      setState(() {
        checkRegister = value;
      });
      SipCubit.instance.helper.unregister();
    } else {
      setState(() {
        checkRegister = value;
      });
      CallService.registerSip(
        helper: SipCubit.instance.helper,
        onSipNone: () {
          setState(() {
            checkRegister = false;
          });
          MySnackBar.showSnackBar(context,
              color: Colors.red, title: translation(context).accNotCfgVoip);
        },
      );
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

  // Initial Selected Value
  String dropdownValue = 'CS';

  // List of items in our dropdown menu
  var items = ['CS', 'Sales'];
  bool isLoading = false;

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
    var extension = getInfoExtension() ?? translation(context).unknow;

    var _pageSize = MediaQuery.of(context).size.height;
    String firstName = userData.firstname;
    String lastName = userData.lastname;
    String phone = userData.phone;
    String email = userData.email;
    return Scaffold(
        bottomNavigationBar: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Align(
                  alignment: Alignment.topLeft,
                  child: Text('MiDesk',
                      style: TextStyle(
                          fontSize: textHeader,
                          color: Colors.black54,
                          fontWeight: FontWeight.bold))),
              Container(
                  padding: const EdgeInsets.only(bottom: 0.0),
                  alignment: Alignment.topLeft,
                  child: Text(translation(context).poweredBy,
                      textAlign: TextAlign.start,
                      style: const TextStyle(color: k9E9E9E))),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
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
                            _handleURLButtonPress(context,
                                AppString.urlTextTerms, AppString.textTerms);
                          },
                          child: SizedBox(
                            child: Text(translation(context).terms,
                                overflow: TextOverflow.visible,
                                style: const TextStyle(
                                    fontWeight: FontWeight.normal,
                                    color: kBlueColor,
                                    fontSize: 12,
                                    decoration: TextDecoration.underline)),
                          ))
                    ])
              ])
            ])),
        body: Container(
          height: _pageSize,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: ListView(padding: EdgeInsets.zero, children: [
            Column(children: [
              const SizedBox(height: 20.0),
              checkimg
                  ? Container(
                      padding: const EdgeInsets.only(top: 10),
                      child: CustomizeAvatar(
                        height: 80,
                        width: 80,
                        image: userData.avatar,
                      ))
                  : SizedBox.square(
                      dimension: 80,
                      child: Image.asset('assets/icon/no_user.png')),
              Stack(
                children: [
                  informationWidget(
                      title: translation(context).namest,
                      widget: Text("${userData.firstname} ${userData.lastname}",
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                  Positioned(
                    right: 15.0,
                    top: 8.0,
                    child: InkResponse(
                      radius: 20.0,
                      child: const Icon(FontAwesomeIcons.penToSquare,
                          size: 18.0, color: Colors.grey),
                      onTap: () async {
                        cubit.notifyChangeField(
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone);
                        var isShowNotify = await showModalBottomSheet(
                          isScrollControlled: true,
                          useRootNavigator: false,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          context: context,
                          builder: (BuildContext dialogContext) {
                            return FractionallySizedBox(
                              heightFactor: 0.9,
                              child: Scaffold(
                                resizeToAvoidBottomInset: false,
                                body: BlocConsumer<SettingCubit, SettingState>(
                                  listener: (dialogContext, state) {
                                    if (state.status ==
                                        StatusSetting.updateFailed) {
                                      MySnackBar.showSnackBar(dialogContext,
                                          title: translation(context).update +
                                              ' ' +
                                              translation(context)
                                                  .fail
                                                  .toLowerCase(),
                                          color: Colors.redAccent);
                                    }
                                  },
                                  builder: (context, state) {
                                    return StatefulBuilder(
                                      builder: (context, setState) => Container(
                                        color: Colors.white,
                                        child: Column(
                                          children: [
                                            Container(
                                                child: Row(
                                                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      IconButton(
                                                        onPressed: () {},
                                                        padding:
                                                            EdgeInsets.zero,
                                                        icon: const Icon(null),
                                                      ),
                                                      Expanded(
                                                          child: Center(
                                                              child: Text(
                                                                  translation(
                                                                          context)
                                                                      .accountSetting,
                                                                  style: TextStyleCustom.dynamicBoldTextStyle(
                                                                      fontSize:
                                                                          18.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      textColor:
                                                                          Colors
                                                                              .white)))),
                                                      IconButton(
                                                          onPressed: () {
                                                            Navigator.pop(
                                                                context);
                                                          },
                                                          padding:
                                                              EdgeInsets.zero,
                                                          color:
                                                              Colors.redAccent,
                                                          icon: const Icon(Icons
                                                              .highlight_remove_sharp))
                                                    ]),
                                                decoration: const BoxDecoration(
                                                    color: kThemeApp),
                                                height: 50.0),
                                            // SizedBox(height: 20),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 40.0,
                                                      vertical: 10),
                                              child: Form(
                                                key: formKey,
                                                child: Column(
                                                  children: [
                                                    const SizedBox(height: 20),
                                                    buildFormFieldEdit(
                                                        data: firstName,
                                                        label:
                                                            translation(context)
                                                                .firstName),
                                                    buildFormFieldEdit(
                                                        data: lastName,
                                                        label:
                                                            translation(context)
                                                                .lastName),
                                                    buildFormFieldEdit(
                                                        data: phone,
                                                        label:
                                                            translation(context)
                                                                .phone),
                                                    buildFormFieldEdit(
                                                        data: email,
                                                        label: 'Email'),
                                                    // Row(children: [
                                                    //   Text("${translation(context).rolesst}:",
                                                    //       style:
                                                    //           TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w500)),
                                                    //   Container(
                                                    //       margin: const EdgeInsets.only(left: 20),
                                                    //       width: 150,
                                                    //       child: DropdownButton2(
                                                    //         underline: const SizedBox(),
                                                    //         buttonDecoration: BoxDecoration(
                                                    //             border: Border.all(color: Colors.grey),
                                                    //             borderRadius: BorderRadius.circular(10)),
                                                    //         buttonHeight: 40,
                                                    //         isExpanded: true,
                                                    //         // Initial Value
                                                    //         value: dropdownvalue,
                                                    //         dropdownDecoration:
                                                    //             BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
                                                    //         // Down Arrow Icon
                                                    //         icon: const Icon(Icons.keyboard_arrow_down),
                                                    //         // Array list of items
                                                    //         items: items.map((String items) {
                                                    //           return DropdownMenuItem(
                                                    //             value: items,
                                                    //             child: Text(items),
                                                    //           );
                                                    //         }).toList(),
                                                    //         // After selecting the desired option,it will
                                                    //         // change button value to selected value
                                                    //         onChanged: (String? newValue) {
                                                    //           setState(() {
                                                    //             dropdownvalue = newValue!;
                                                    //           });
                                                    //         },
                                                    //       ))
                                                    // ])
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20.0),
                                            SizedBox(
                                              height: 40.0,
                                              width: 200.0,
                                              child: OutlinedButton(
                                                  style: ButtonStyle(
                                                      backgroundColor:
                                                          MaterialStateProperty
                                                              .all(
                                                                  Colors.green),
                                                      shape: MaterialStatePropertyAll(
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          15.0)))),
                                                  onPressed: () async {
                                                    if (formKey.currentState!
                                                        .validate()) {
                                                      if (cubit.isUpdated()) {
                                                        setState(() {
                                                          isLoading = true;
                                                        });
                                                        var result = await cubit
                                                            .handleUpdateProfile();
                                                        if (result) {
                                                          Navigator.pop(
                                                              context, true);
                                                        }
                                                        setState(() {
                                                          isLoading = false;
                                                        });
                                                      } else {}
                                                    }
                                                  },
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                          translation(context)
                                                              .update
                                                              .toUpperCase(),
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500)),
                                                      const SizedBox(width: 4),
                                                      if (isLoading)
                                                        const CupertinoActivityIndicator()
                                                    ],
                                                  )),
                                            )
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        );
                        if (isShowNotify != null && isShowNotify) {
                          MySnackBar.showSnackBar(context,
                              title:
                                  "${translation(context).update} ${translation(context).success.toLowerCase()}",
                              color: kThemeApp);
                        }
                        setState(() {});
                      },
                    ),
                  )
                ],
              ),
              informationWidget(
                  title: translation(context).departmentst,
                  widget: Wrap(children: [Text(value)])),
              informationWidget(
                  title: translation(context).accountTypest,
                  widget: Text(name)),
              informationWidget(
                  title: translation(context).rolesst,
                  widget: Text('${user.roles.nameRoles.name}')),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // Đặt crossAxisAlignment thành CrossAxisAlignment.start
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                          // width: SizeExtension.screenWidth! * 0.50,
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                            Text(translation(context).extensionst,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(width: 48.0),
                            Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2.0),
                                child: Text(extension,
                                    style: const TextStyle(fontSize: 15)))
                          ])),
                      const SizedBox(height: 5.0),
                      Row(
                        children: [
                          Text(
                              checkRegister
                                  ? translation(context).onlinest
                                  : translation(context).offlinest,
                              style: TextStyle(
                                fontSize: 12,
                                color: checkRegister
                                    ? kThemeApp
                                    : Colors.grey.withOpacity(0.6),
                              )),
                          Container(
                              margin: const EdgeInsets.only(left: 5.0),
                              decoration: BoxDecoration(
                                  color: checkRegister
                                      ? kThemeApp
                                      : Colors.grey.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(10.0)),
                              child: const SizedBox(width: 10.0, height: 10.0))
                        ],
                      ),
                    ]),
                Switch(
                    value: checkRegister,
                    onChanged: (value) {
                      handleEvent(value);
                    },
                    inactiveTrackColor:
                        checkRegister ? Colors.green : Colors.grey,
                    activeTrackColor:
                        checkRegister ? Colors.green : Colors.grey,
                    activeColor: checkRegister ? Colors.white : Colors.white)
              ]),
            ]),
            const Divider(thickness: 1.5),
            const SizedBox(height: 10.0),
            Text(translation(context).settings,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            Container(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                // padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                    // color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20.0)),
                alignment: Alignment.centerLeft,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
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
                                                borderRadius: BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(20.0),
                                                    topRight:
                                                        Radius.circular(20.0))),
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
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(20.0))),
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  buildFlagItem(
                                                      context: context,
                                                      onTap: () {
                                                        changeLanguages(
                                                            0, "en");
                                                        Navigator.pop(context);
                                                      },
                                                      country: '🇬🇧   English',
                                                      trailing: 0),
                                                  Container(
                                                      height: 1.0,
                                                      color: Colors.grey[350]),
                                                  buildFlagItem(
                                                      context: context,
                                                      onTap: () {
                                                        changeLanguages(
                                                            1, "vi");
                                                        Navigator.pop(context);
                                                      },
                                                      country:
                                                          '🇻🇳   Việt Nam',
                                                      trailing: 1)
                                                ]))
                                      ]));
                            },
                            context: context,
                          )
                        },
                        child: buildButton(
                            icon: FontAwesomeIcons.globe,
                            data: "\t" + translation(context).language),
                      ),
                      GestureDetector(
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
                                        child: const ChangePasswordScreen())));
                          }),
                      if (CallService.getInfoSip()?.extension != null)
                        BlocBuilder<HomeCubit, HomeState>(
                          builder: (context, state) {
                            //initial for button call
                            bool keyButton =
                                PreferenceUtils.getBool('addButtonCall') ??
                                    false;
                            log('keyButton $keyButton');
                            BlocProvider.of<HomeCubit>(context)
                                .updateStateButton(keyButton);

                            return SizedBox(
                              height: 25,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(children: [
                                    const Icon(Icons.call,
                                        size: 18, color: Colors.grey),
                                    const SizedBox(width: 8.0),
                                    Text(translation(context).addButtonCall,
                                        style: const TextStyle(
                                            color: Color.fromARGB(
                                                255, 93, 153, 95),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14))
                                  ]),
                                  Switch(
                                      value: keyButton,
                                      onChanged: (value) {
                                        bool? keyButton =
                                            PreferenceUtils.getBool(
                                                    'addButtonCall') ??
                                                false;
                                        log('ontap key $keyButton');
                                        PreferenceUtils.setBool(
                                            'addButtonCall', !keyButton);
                                        BlocProvider.of<HomeCubit>(context)
                                            .updateStateButton(!keyButton);
                                      },
                                      inactiveTrackColor: keyButton
                                          ? Colors.green
                                          : Colors.grey,
                                      activeTrackColor: keyButton
                                          ? Colors.green
                                          : Colors.grey,
                                      activeColor: Colors.white),
                                ],
                              ),
                            );
                            // return GestureDetector(
                            //     // borderRadius:
                            //     //     const BorderRadius.all(Radius.circular(5.0)),
                            //     child: buildButton(icon: FontAwesomeIcons.phone, data: "\t" + 'Thêm nút gọi điện'),
                            //     onTap: () {
                            //       BlocProvider.of<HomeCubit>(context).updateStateButton(state.activeCall);
                            //       log('state.activeCall ${state.activeCall}');
                            //     });
                          },
                        ),
                      if (Platform.isAndroid)
                        GestureDetector(
                          onTap: () => handleLaunchApp(!canAutoLaunch),
                          child: Container(
                            margin: const EdgeInsets.only(top: 8.0),
                            height: 35.0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                buildButton(
                                    icon: Icons.launch,
                                    data: "\t" +
                                        translation(context).autoLaunchApp),
                                Switch(
                                  value: canAutoLaunch,
                                  onChanged: handleLaunchApp,
                                  inactiveTrackColor: canAutoLaunch
                                      ? Colors.green
                                      : Colors.grey,
                                  activeTrackColor: canAutoLaunch
                                      ? Colors.green
                                      : Colors.grey,
                                  activeColor: canAutoLaunch
                                      ? Colors.white
                                      : Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (kDebugMode)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // TextButton(
                            //   child: Text("avc"),
                            //   onPressed: () {
                            //     // MyNavigator.pushScreen(context, UserDetailScreen());
                            //   },
                            // ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text("Module",
                                  style:
                                      TextStyle(fontWeight: FontWeight.w500)),
                            ),
                            GestureDetector(
                                // borderRadius:
                                //     const BorderRadius.all(Radius.circular(5.0)),
                                child: buildButton(
                                    icon: null,
                                    image: Image.asset(
                                        'assets/icon/calendar.png',
                                        color: '737373'.HexToColor()),
                                    data: "\t" + translation(context).event),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => ScreenEvent(
                                                scrollController:
                                                    ScrollController(),
                                              )));
                                }),
                            GestureDetector(
                                // borderRadius:
                                //     const BorderRadius.all(Radius.circular(5.0)),
                                child: buildButton(
                                    icon: null,
                                    image: Image.asset(
                                        'assets/icon/bag-shopping.png',
                                        color: '737373'.HexToColor()),
                                    data: "\t" + 'Order'),
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => BlocProvider(
                                                create: (context) =>
                                                    OrderCubit(),
                                                child: ScreenOrder(
                                                    scrollController: widget
                                                        .scrollController),
                                                lazy: true,
                                              )));
                                  // BlocProvider<OrderCubit>(create: (context) => OrderCubit(), child: const ScreenOrder()),
                                }),
                          ],
                        ),
                      // if (kDebugMode)
                      // GestureDetector(
                      //     // borderRadius:
                      //     //     const BorderRadius.all(Radius.circular(5.0)),
                      //     child: buildButton(icon: FontAwesomeIcons.chartColumn, data: "\t" '${translation(context).report}'),
                      //     onTap: () {
                      //       Navigator.push(
                      //           context,
                      //           MaterialPageRoute(
                      //               builder: (context) => BlocProvider(
                      //                     create: (context) => ChartCubit(SettingRepo()),
                      //                     child: const ChartScreenMain(),
                      //                   ))).then((data) {
                      //         BlocProvider.of<TicketsCubit>(context).fetchAgentByName('');
                      //       });
                      //     })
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
                    ChatCubit.chatsOriginal = [];
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(FontAwesomeIcons.powerOff, size: 12.0),
                        const SizedBox(width: 4),
                        Text(
                          translation(context).logout,
                          style: const TextStyle(
                              color: kWhiteColor, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  )),
            ),
          ]),
        ));
  }

  Widget buildFormFieldEdit(
      {String label = '',
      String? data,
      TypeUpdateUser? type = TypeUpdateUser.firstName}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: TextFormField(
        initialValue: data,
        keyboardType: (label) == 'Phone' || label == 'Điện thoại'
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 17),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue)),
        ),
        onChanged: (value) {
          switch (label) {
            case "First name":
            case "Họ":
              cubit.notifyChangeField(firstName: value);
            case "Last name":
            case "Tên":
              cubit.notifyChangeField(lastName: value);
            case "Phone":
            case "Điện thoại":
              cubit.notifyChangeField(phone: value);
            case "Email":
              cubit.notifyChangeField(email: value);
            case "Roles":
            case "Vai trò":
              cubit.notifyChangeField(roles: value);
          }
        },
        onFieldSubmitted: (data) {},
        validator: (value) {
          if (value == null ||
              value.isEmpty && label != 'Phone' && label != 'Điện thoại') {
            return '${translation(context).alertEmpty}';
          }
          if (label == 'Email') {
            if (!MyValidator.isValidEmail(value)) {
              return translation(context).alertEmailFormat;
            }
          }
          if (label == 'Điện thoại' || label == 'Phone') {
            if (value.length < 8 || value.length > 15) {
              return translation(context).alertlengthPhone;
            }
            bool containCharacter = MyValidator.containsNonNumeric(value);
            if (containCharacter == true) {
              return translation(context).alertContainCharacter;
            }
          }
          return null;
        },
      ),
    );
  }

  void _handleURLButtonPress(BuildContext context, String url, String title) {
    Navigator.pushNamed(context, RoutePaths.screen_webView,
        arguments: ArgWebView(url, title));
  }

  Widget buildButton(
      {required String data,
      IconData? icon,
      dynamic image,
      double size = 14.0}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(
            child: icon == null
                ? image
                : Icon(icon, size: size, color: Colors.black54),
            width: 18,
            height: 18,
          ),
          const SizedBox(width: 5.0),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            child: Text(data,
                style: const TextStyle(
                    color: Color.fromARGB(255, 93, 153, 95),
                    fontWeight: FontWeight.w500)),
          )
        ],
      ),
    );
  }

  void handleLaunchApp(bool canLaunch) async {
    if (canLaunch) {
      canAutoLaunch = await Permission.systemAlertWindow.isGranted;
      if (!canAutoLaunch) {
        SipCubit.instance.isBlockLife = true;
        canAutoLaunch =
            (await Permission.systemAlertWindow.request()).isGranted;
        SipCubit.instance.isBlockLife = false;
      } else {
        PreferenceUtils.setBool(PrefKey.isAllowLaunchApp, true);
      }
      setState(() {});
    } else {
      AppDialog.warningLaunchApp(
        context: context,
        onOk: () {
          setState(() {
            canAutoLaunch = false;
          });
        },
        onCancel: () {},
      );
    }
  }

  String? getInfoExtension() {
    // return null;
    SipInfo? sipInfo = DecryptionUtil.getSipInfo();
    if (sipInfo != null) {
      return sipInfo.extension;
    }
    return null;
  }
}

enum TypeUpdateUser { firstName, lastName, phone, email, roles }
