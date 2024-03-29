// ignore_for_file: use_build_context_synchronously, unused_local_variable, prefer_interpolation_to_compose_strings
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/call/bloc_call_event.dart';
import 'package:midesk/bloc/call/bloc_call_state.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/model/home/ticket/ticket/new_ticket_offline.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/contact/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/Ticket_screen.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/common.dart';
import '../../bloc/call/bloc_call.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../main.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/user/user_locator.dart';
import '../../network/api_provider/ticket_api.dart';
import '../../network/app_exception.dart';
import '../../service/isar_service/isar_service.dart';
import '../../service/network_service/network_service.dart';
import '../../service/service_location.dart';
import '../../utils/preference_utils.dart';
import '../chat/chat_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/screen/Setting_screen.dart';
import 'bottomNav/ticket/component/show_hidden_bottombar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

bool mountedSocket = false;

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> implements MiFoneHelperListener, WidgetsBindingObserver {
  ScrollController scrollController = ScrollController();
  ScrollController homecontroller = ScrollController();
  var auth = Authorize();
  late TicketNewCubit cubit;
  late TicketsCubit cubitTickets;
  late TicketDetailCubit cubitDetail;
  String deviceTokenVOIP = "";
  int count = 1;
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  late final CallBloc bloc;
  final MiFoneHelper _helper = MiFoneHelper();
  TicketAPI api = TicketAPI();
  MethodChannel channel = const MethodChannel("channel_check_flag");
  bool isIncomingFlag = false;

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void initState() {
    scrollController = ScrollController();
    init();
    cubitTickets = BlocProvider.of<TicketsCubit>(context);
    // BlocProvider.of<AuthenticationBloc>(context)
    //               .add(AuthenticationLoggedOut());
    MifoneService.init();
    _helper.addMiFoneHelperListener(this);
    bloc = CallBloc(helper: _helper);
    bloc.add(FetchConfigEvent());
    super.initState();
    BlocProvider.of<NotificationCubit>(context).fetchNotifications(id: locator.get<UserLocator>().getId());
    initNetWork();
  }

  List<TicketOffline> parseJsonToList(String jsonString) {
    String json = '[$jsonString]';
    final parsed = jsonDecode(json);
    return List<TicketOffline>.from(parsed.map((userJson) => TicketOffline.fromJson(userJson)));
  }

  Future handleCreateTicket() async {
    String ticketOff = PreferenceUtils.getString('ticketOff') ?? "";
    print('value ticketOff $ticketOff');
    if (ticketOff != "" || ticketOff.isNotEmpty) {
      List<TicketOffline> users = parseJsonToList(ticketOff);
      for (var item in users) {
        if (item.user_id == '') {
          var contact = DataContacts(
              id: 1,
              groupid: 2,
              contactId: '0',
              honor: '1',
              firstname: 'firstname',
              lastname: 'lastname',
              fullname: item.name,
              avatar: 'avatar',
              phone: item.phone,
              email: 'email',
              address: 'address',
              datecreate: 0,
              dateupdate: 0);
          //get data file
          List<XFile> files = [];
          for (var it in item.file) {
            files.add(XFile(it));
          }
          await api
              .createTicketAPI(
                  title: item.title,
                  contact: contact,
                  idAssign: int.parse(item.assign),
                  content: item.content,
                  private: int.parse(item.private),
                  files: files,
                  idPriority: int.parse(item.priority),
                  idCategory: item.category,
                  idTag: item.tag,
                  idLabel: item.label)
              .whenComplete(() {
            refreshTicketOff();
          }).onError((AppException error, stackTrace) {
            return Future.error(error);
          });
        } else {
          //get data file from local
          List<XFile> files = [];
          for (var it in item.file) {
            files.add(XFile(it));
          }

          await api
              .createTicketTakeMeAPI(
                  title: item.title,
                  idRequester: item.user_id,
                  private: int.parse(item.private),
                  idAssign: int.parse(item.assign),
                  content: item.content,
                  // images: images,
                  files: files,
                  idPriority: int.parse(item.priority),
                  idCategory: item.category,
                  idTag: item.tag,
                  idLabel: item.label)
              .whenComplete(() {
            refreshTicketOff();
          }).onError((AppException error, stackTrace) {
            return Future.error(error);
          });
        }
      }
    }

    // }
  }

  void refreshTicketOff() {
    cubitTickets.getTotalTicketcubit();
    cubitTickets.alertCreateTicketOff();
    cubitTickets.fetchTickets(
        refresh: false,
        filter: TicketsCubit.valueFilterSelected,
        id: cubitTickets.id,
        time: cubitTickets.time,
        status: cubitTickets.status,
        assigneeId: cubitTickets.assigneeId,
        departmentId: cubitTickets.departmentId,
        priority: cubitTickets.priority,
        requesterId: cubitTickets.requesterId);
    PreferenceUtils.remove('ticketOff');
    IsarService().deleteAllDetailTicket();
  }

  void initNetWork() async {
    InternetConnectionChecker().onStatusChange.listen(
      (InternetConnectionStatus status) async {
        switch (status) {
          case InternetConnectionStatus.connected:
            print('có internet initNetWork'); //function call api create ticket
            setState(() => {MyApp.network = NetworkStatus.connect, handleCreateTicket()});
            // ScaffoldMessenger.of(locator<NavigationService>().navigatorKey.currentContext!)
            //     .showSnackBar(SnackBar(content: Text('Calling API!')));
            // handleCreateTicket();
            break;
          case InternetConnectionStatus.disconnected:
            print('không có internet initNetWork');
            setState(() => MyApp.network = NetworkStatus.disconnect);
            break;
        }
      },
    );
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    print("[CHECK LifeCycleState:  $state]");
    if (state == AppLifecycleState.detached) {
      PreferenceUtils.setBool('stateInternet', false);
      //Check call when open app from background
    }
  }

  init() async {
    String deviceToken = await getDeviceToken();
    print("TOKEN PUSH NOTIFICATION  [$deviceToken]");
    PreferenceUtils.setString("key-tokenFirebase", deviceToken);
    String platformDevice = await Common().getPlatform();
    String? deviceId = await Common().getId();
    String? deviceName = await Common().getDeviceName();
    var dataUser = locator.get<UserLocator>().getUser().data_user;
    await FirebaseTokenRepository()
        .insertToken(deviceToken, platformDevice, deviceId!, deviceName!, dataUser.agent_id, dataUser.extension)
        .then((value) => {
              print("[PUSH TOKEN TO SERVER]  ${value.toString()}"),
              PreferenceUtils.setBool("key-PushNotification", true),
            });

    bool isIncoming = await checkIncomingFlag();
    print('Is incoming flag: $isIncoming');
  }

  Future<bool> checkIncomingFlag() async {
    try {
      final bool isIncomingFlag = await channel.invokeMethod('check_flag_incoming');
      return isIncomingFlag;
    } on PlatformException catch (e) {
      print('Error: ${e.message}');
      return false;
    }
  }

  int selectedIndex = 0;

  int bottomSelectedIndex = 0;
  bool statusCallback = false;

  @override
  Widget build(BuildContext context) {
    auth.init(locator.get<UserLocator>().getUserMap());
    SizeExtension().init(context);
    return BlocProvider(
        create: (context) => bloc,
        child: Builder(builder: (context) {
          return BlocListener<CallBloc, CallBlocState>(
              listenWhen: (prev, curr) {
                return curr is FetchConfigSuccess || curr is RegisterCallLoaded || curr is IncomingCallState;
              },
              listener: (context, state) {
                // if (state is IncomingCallState) {

                // }
              },
              child: WillPopScope(
                  onWillPop: () async => false,
                  child: Scaffold(
                      bottomNavigationBar: ShowHideBottomBar(
                          scrollController: scrollController,
                          height:
                              Platform.isIOS ? (SizeExtension.safeBlockVertical! * 8) : (SizeExtension.safeBlockVertical! * 6.8),
                          child: BottomNavigationBar(
                              selectedFontSize: (SizeExtension.safeBlockHorizontal! * 2.5),
                              unselectedFontSize: SizeExtension.safeBlockHorizontal! * 2.5,
                              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
                              unselectedItemColor: Colors.black,
                              selectedItemColor: Colors.blue,
                              backgroundColor: kF4F4F4,
                              items: <BottomNavigationBarItem>[
                                BottomNavigationBarItem(
                                    activeIcon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5.0),
                                        child: Image.asset('assets/images/ticket.png',
                                            color: kBlueColor,
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6)),
                                    label: AppLocalizations.of(context)!.ticket,
                                    icon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Image.asset('assets/images/ticket.png',
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6))),
                                if (auth.IsView('social'))
                                  BottomNavigationBarItem(
                                      activeIcon: Padding(
                                          padding: const EdgeInsets.only(bottom: 5),
                                          child: Image.asset('assets/images/chatt.png',
                                              color: kBlueColor,
                                              width: SizeExtension.safeBlockVertical! * 8,
                                              height: SizeExtension.safeBlockHorizontal! * 6)),
                                      //label: AppString.textMessage,
                                      label: AppLocalizations.of(context)!.message,
                                      icon: Padding(
                                          padding: const EdgeInsets.only(bottom: 5),
                                          child: Image.asset('assets/images/chatt.png',
                                              width: SizeExtension.safeBlockVertical! * 8,
                                              height: SizeExtension.safeBlockHorizontal! * 6))),
                                BottomNavigationBarItem(
                                    activeIcon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Image.asset('assets/images/people.png',
                                            color: kBlueColor,
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6)),
                                    label: translation(context).contact,
                                    // label: translation(context).contact,
                                    icon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Image.asset('assets/images/people.png',
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6))),
                                if (auth.IsView('social'))
                                  BottomNavigationBarItem(
                                      activeIcon: Padding(
                                          padding: const EdgeInsets.only(bottom: 5),
                                          child: Image.asset('assets/images/bell_ring.png',
                                              color: kBlueColor,
                                              width: SizeExtension.safeBlockVertical! * 8,
                                              height: SizeExtension.safeBlockHorizontal! * 6)),
                                      label: translation(context).notification,
                                      // label: translation(context).notification,
                                      icon: StreamBuilder(
                                          stream: context.read<NotificationCubit>().countReadStream.stream,
                                          builder: (context, snapshot) {
                                            if (snapshot.hasData) {
                                              return (snapshot.data != 0)
                                                  ? Stack(
                                                      children: [
                                                        Padding(
                                                            padding: const EdgeInsets.only(bottom: 5),
                                                            child: Stack(children: [
                                                              Image.asset('assets/images/bell_ring.png',
                                                                  width: SizeExtension.safeBlockVertical! * 8,
                                                                  height: SizeExtension.safeBlockHorizontal! * 6)
                                                            ])),
                                                        Positioned(
                                                          right: 18.0,
                                                          child: Container(
                                                              decoration: BoxDecoration(
                                                                  color: Colors.red, borderRadius: BorderRadius.circular(5.0)),
                                                              height: 12.0,
                                                              width: 12.0,
                                                              child: Text(
                                                                  textAlign: TextAlign.center,
                                                                  '${snapshot.data}',
                                                                  style: const TextStyle(color: Colors.white, fontSize: 10.0))),
                                                        )
                                                      ],
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets.only(bottom: 5),
                                                      child: Stack(children: [
                                                        Image.asset('assets/images/bell_ring.png',
                                                            width: SizeExtension.safeBlockVertical! * 8,
                                                            height: SizeExtension.safeBlockHorizontal! * 6)
                                                      ]));
                                            }
                                            return Padding(
                                                padding: const EdgeInsets.only(bottom: 5),
                                                child: Image.asset('assets/images/bell_ring.png',
                                                    width: SizeExtension.safeBlockVertical! * 8,
                                                    height: SizeExtension.safeBlockHorizontal! * 6));
                                          })),
                                BottomNavigationBarItem(
                                    activeIcon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Image.asset('assets/images/settings.png',
                                            color: kBlueColor,
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6)),
                                    label: translation(context).settings,
                                    // label: translation(context).setting,
                                    icon: Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Image.asset('assets/images/settings.png',
                                            width: SizeExtension.safeBlockVertical! * 8,
                                            height: SizeExtension.safeBlockHorizontal! * 6))),
                              ],
                              currentIndex: bottomSelectedIndex,
                              onTap: (index) {
                                setState(() {
                                  bottomSelectedIndex = index;
                                  selectedIndex = index;
                                });
                              })),
                      body: BlocBuilder<CallBloc, CallBlocState>(builder: (context, state) {
                        return _buildBody();
                      }))));
        }));
  }

  Future getDeviceToken() async {
    FirebaseMessaging.instance.requestPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String? deviceToken = await firebaseMessage.getToken();
    return (deviceToken == null) ? "" : deviceToken;
  }

  _buildBody() {
    bool isCheckMess = (auth.IsView('social'));
    bool isCheckContact = (auth.IsView('contact'));
    int index = selectedIndex + 1;
    if (isCheckMess == false) {
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
        case 1:
          return ContactScreen(scrollController: scrollController);
        case 2:
          return SettingScreen();
        default:
          return TicketScreen(scrollController: scrollController);
      }
    } else {
      switch (selectedIndex) {
        case 0:
          return TicketScreen(scrollController: scrollController);
        case 1:
          return ChatsScreen(scrollController: scrollController);
        case 2:
          return ContactScreen(scrollController: scrollController);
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
  void callStateChanged(Call call, CallState state) {
    if (state.state.toString() == 'CallStateEnum.CALL_INITIATION') {
      String remoteCall = call.remote_identity.toString();
      MifoneService.instance.initial(call);
      Navigator.push(context, MaterialPageRoute(builder: (context) => CallScreenWidget(_helper, call, call.direction)))
          .then((_) => setState(() {}));
    }
  }

  @override
  void onNewMessage(MiFoneMessageRequest msg) {
    // TODO: implement onNewMessage
  }

  @override
  void onNewNotify(Notify ntf) {
    // TODO: implement onNewNotify
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    // TODO: implement registrationStateChanged
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }

  @override
  void didChangeAccessibilityFeatures() {
    // TODO: implement didChangeAccessibilityFeatures
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // TODO: implement didChangeLocales
  }

  @override
  void didChangeMetrics() {
    // TODO: implement didChangeMetrics
  }

  @override
  void didChangePlatformBrightness() {
    // TODO: implement didChangePlatformBrightness
  }

  @override
  void didChangeTextScaleFactor() {
    // TODO: implement didChangeTextScaleFactor
  }

  @override
  void didHaveMemoryPressure() {
    // TODO: implement didHaveMemoryPressure
  }

  @override
  Future<bool> didPopRoute() {
    // TODO: implement didPopRoute
    throw UnimplementedError();
  }

  @override
  Future<bool> didPushRoute(String route) {
    // TODO: implement didPushRoute
    throw UnimplementedError();
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    // TODO: implement didPushRouteInformation
    throw UnimplementedError();
  }

  @override
  Future<AppExitResponse> didRequestAppExit() {
    // TODO: implement didRequestAppExit
    throw UnimplementedError();
  }
}
