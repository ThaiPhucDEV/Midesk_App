// ignore_for_file: use_build_context_synchronously, unused_local_variable, prefer_interpolation_to_compose_strings
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/bloc/sip/state.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/model/home/ticket/ticket/new_ticket_offline.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/contact/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/Ticket_screen.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/action/debounce.dart';
import 'package:midesk/utils/app_method_channel.dart';
import 'package:midesk/utils/common.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../bloc/chat_bloc/chat_cubit.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../main.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/user/user_locator.dart';
import '../../network/api_provider/ticket_api.dart';
import '../../network/app_exception.dart';
import '../../service/isar_service/isar_service.dart';
import '../../service/service_location.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../service/status_network/network_service.dart';
import '../../utils/preference_utils.dart';
import '../chat/chat_screen.dart';
import 'bottomNav/notification/Nofiti_screen.dart';
import 'bottomNav/setting/screen/Setting_screen.dart';
import 'bottomNav/ticket/component/show_hidden_bottombar.dart';

bool mountedSocket = false;

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> implements WidgetsBindingObserver {
  ScrollController scrollController = ScrollController();
  var auth = Authorize();
  late TicketNewCubit cubit;
  late TicketsCubit cubitTickets;
  late TicketDetailCubit cubitDetail;
  var socket = SocketChat();
  String deviceTokenVOIP = "";
  int count = 1;
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  TicketAPI api = TicketAPI();
  bool isIncomingFlag = false;

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    init();
    scrollController = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    // socket.connect();
    cubitTickets = BlocProvider.of<TicketsCubit>(context);
    super.initState();
    initNetWork();
    //init data contact for isar
    context.read<TicketNewCubit>().fetchRequester();
    fetchNotify();
  }

  void fetchNotify() {
    var getId = locator<UserLocator>().getId();
    context.read<NotificationCubit>().fetchNotifications(id: getId);
  }

  static List<TicketOffline> parseJsonToList(String jsonString) {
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
              .whenComplete(() async {
            await refreshTicketOff();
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
              .then((data) async {
            await refreshTicketOff();
          }).onError((AppException error, stackTrace) {
            return Future.error(error);
          });
        }
      }
    }

    // }
  }

  refreshTicketOff() async {
    cubitTickets.getTotalTicketCubit();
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
    if (CallingPage.isOpening) return;
    if (Platform.isAndroid) {
      if (state == AppLifecycleState.hidden) {
        if (SipCubit.instance.helper.registered || SipCubit.instance.helper.connecting) {
          SipCubit.instance.unregister(isFromMinimizeState: true);
        }
      } else if (state == AppLifecycleState.resumed) {
        if (!SipCubit.instance.helper.registered) CallService.registerSip();
      }
    } else {
      if (state == AppLifecycleState.resumed) {
        if (!SipCubit.instance.helper.registered) {
          CallService.registerSip();
        }
      } else if (state == AppLifecycleState.inactive) {
        if (SipCubit.instance.helper.registered || SipCubit.instance.helper.connecting) {
          SipCubit.instance.unregister();
        }
      } else if (state == AppLifecycleState.hidden) {
        await AppMethodChannel.instance.invokeMethod(MethodKey.closeApp);
      }
    }
    if (state == AppLifecycleState.detached) {
      PreferenceUtils.setBool('stateInternet', false);
      //Check call when open app from background
    }
  }

  init() async {
    SipCubit.initial();
    SipCubit.instance.initCubit();
    bool isIncomingFromPusher = await checkIncomingFlag();
    if (isIncomingFromPusher) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CallingPage(
            isCallOut: false,
            isFromPusher: true,
            extension: "Incoming call",
            displayName: 'Incoming call',
          ),
        ),
      );
    } else {}
    initChat();
    await checkMicroPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String tokenFirebase = await firebaseMessage.getToken() ?? '';
    print("=====>> TOKEN PUSH NOTIFICATION  [$tokenFirebase]");
    PreferenceUtils.setString("key-tokenFirebase", tokenFirebase);
    String platformDevice = await Common().getPlatform();
    String? deviceId = await Common().getId();
    String? deviceName = await Common().getDeviceName();
    var dataUser = locator.get<UserLocator>().getUser().data_user;
    String? tokenPushApns;
    if (Platform.isIOS) {
      tokenPushApns = await AppMethodChannel.instance.invokeMethod(MethodKey.getTokenVoip);
    }
    await FirebaseTokenRepository()
        .insertToken(tokenFirebase, platformDevice, deviceId!, deviceName!, dataUser.agent_id,
            dataUser.extension,
            apnsToken: tokenPushApns)
        .then((value) => {
              print("[PUSH TOKEN TO SERVER]  ${value.toString()}"),
              PreferenceUtils.setBool("key-PushNotification", true),
            });
  }

  // initial for chat
  void initChat() {
    var cubit = BlocProvider.of<ChatCubit>(context);
    List.generate(4, (index) {
      log('element chat $index');
      return cubit.fetchChatFromNetwork(index: index);
    });
    // cubit.fetchChatFromNetwork(index: 0);
    // cubit.fetchChatFromNetwork(index: 1);
    // cubit.fetchChatFromNetwork(index: 2);
    // cubit.fetchChatFromNetwork(index: 3);
  }

  Future<bool> checkIncomingFlag() async {
    if (Platform.isAndroid) {
      bool isIncomingFlag = PreferenceUtils.getBool(PrefKey.isIncomingFromFCM) ?? false;
      return isIncomingFlag;
    } else {
      bool isIncomingFlag = await AppMethodChannel.instance.invokeMethod('check_flag_incoming');
      return isIncomingFlag;
    }
  }

  int selectedIndex = 0;

  int bottomSelectedIndex = 0;
  bool statusCallback = false;
  Debouncer timer = Debouncer();

  @override
  Widget build(BuildContext context) {
    auth.init(locator.get<UserLocator>().getUserMap());
    SizeExtension().init(context);
    return Builder(builder: (context) {
      return WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          bottomNavigationBar: ShowHideBottomBar(
            scrollController: scrollController,
            height: Platform.isIOS
                ? (SizeExtension.safeBlockVertical! * 8)
                : (SizeExtension.safeBlockVertical! * 6.8),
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
                      icon: BlocConsumer<TicketsCubit, TicketsState>(listener: (context, state) {
                        timer.run(() {
                          context
                              .read<NotificationCubit>()
                              .fetchNotifications(id: locator.get<UserLocator>().getId());
                        }, milisecon: 3000);
                      }, builder: (context, state) {
                        return BlocBuilder<NotificationCubit, NotificationState>(
                            builder: (context, state) {
                          return state.countUnread == 0
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Image.asset('assets/images/bell_ring.png',
                                      width: SizeExtension.safeBlockVertical! * 8,
                                      height: SizeExtension.safeBlockHorizontal! * 6))
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Badge(
                                      alignment: Alignment.topCenter,
                                      offset: Offset(8, -4),
                                      backgroundColor: kredAccent,
                                      label: Text('${state.countUnread}'),
                                      child: Image.asset('assets/images/bell_ring.png',
                                          width: SizeExtension.safeBlockVertical! * 8,
                                          height: SizeExtension.safeBlockHorizontal! * 6)));
                        });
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
              },
            ),
          ),
          body: BlocProvider(
            create: (context) => SipCubit.instance,
            child: BlocListener<SipCubit, SipState>(
              listener: (context, state) {
                if (state is SipIncomingCallState) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CallingPage(
                        isCallOut: false,
                        currCall: state.call,
                        extension: state.call.remote_identity!,
                        displayName: state.call.remote_identity!,
                      ),
                    ),
                  );
                }
              },
              child: _buildBody(),
            ),
          ),
        ),
      );
    });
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
  void didChangeAccessibilityFeatures() {
    // TODO: implement didChangeAccessibilityFeatures
  }
  Future<void> checkMicroPermission() async {
    var isStatusMicGranted = await Permission.microphone.isGranted;
    if (!isStatusMicGranted) {
      PermissionStatus permission = await Permission.microphone.request();
    }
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
