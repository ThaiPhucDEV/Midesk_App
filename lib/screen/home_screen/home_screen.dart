// ignore_for_file: use_build_context_synchronously, unused_local_variable, prefer_interpolation_to_compose_strings
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:upgrader/upgrader.dart';

import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../screen/home_screen/export_home.dart';
import 'bottomNav/ticket/export/export_ticket_detail.dart';

bool mountedSocket = false;

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen>
    implements WidgetsBindingObserver {
  ScrollController scrollController = ScrollController();
  late TicketNewCubit cubit;
  late TicketsCubit cubitTickets;
  late TicketDetailCubit cubitDetail;

  // SocketChat socket;
  String deviceTokenVOIP = "";
  int count = 1;
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  TicketAPI api = TicketAPI();
  bool isIncomingFlag = false;
  List<String> listBottomBar = [];
  late String lateURL;
  late String packageInfo;
  bool isOldVersion = false;
  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  void initState() {
    Authorize().init(locator.get<UserLocator>().getUserMap());
    init();

    subScribeTopicChat();
    scrollController = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    cubitTickets = BlocProvider.of<TicketsCubit>(context);
    cubitTickets.initSocket();
    print('initSocket TicketsCubit');
    super.initState();
    //init data contact for isar
    context.read<TicketNewCubit>().fetchRequester();
    fetchNotify();
    _handleBottomBar();
    checkForVersion();
    log('listBottomBars $listBottomBar');
  }

  Future<void> launchUpdateUrl() async {
    if (lateURL.isNotEmpty && await canLaunchUrl(Uri.parse(lateURL!))) {
      await launchUrl(Uri.parse(lateURL));
    } else {
      displayNotifyVersion(success: false);
      log('Không thể mở link cập nhật.');
    }
  }

  Future<void> checkForVersion() async {
    final upgrade = Upgrader();
    await upgrade.initialize();
    packageInfo = upgrade.currentAppStoreVersion ?? "";
    setState(() {
      isOldVersion = upgrade.isUpdateAvailable();
      lateURL = upgrade.currentAppStoreListingURL ?? "null";
    });
    if (isOldVersion) {
      displayNotifyVersion(version: packageInfo);
    } else {
      log("new Version");
    }
  }

//show snack bar notify
  void displayNotifyVersion({bool success = true, String version = ''}) {
    String hasVersion = translation(context).alertNotifyVersion(version);
    String errorVersion = translation(context).updateStoreError;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        backgroundColor: success ? Colors.green.shade400 : Colors.red,
        duration: const Duration(seconds: 10),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
            textColor: Colors.white,
            label: success ? translation(context).update : '',
            onPressed: success ? () => launchUpdateUrl() : () => null),
        content: Text(success ? hasVersion : errorVersion)));
  }

  void subScribeTopicChat() {
    //subscribe to listen update from fcm
    String keyDomain = PreferenceUtils.getString('keyDomain') ?? "";
    User profileUser = locator.get<UserLocator>().getUser();
    String idAgent = profileUser.data_user.agent_id.toString();

    String key = keyDomain + "_$idAgent";
    print('key Scribe $key');
    FirebaseMessaging.instance.subscribeToTopic(key).then((value) {
      print('Đã đăng ký vào topic "$key"');
    }).catchError((e) {
      print('Lỗi khi đăng ký vào topic: $e');
    });
  }

  _handleBottomBar() async {
    var getProfile = PreferenceUtils.getString("profile") ?? "";
    var userMenu = PreferenceUtils.getString("userMenu") ?? "";

    var fullPer = [
      'Ticket',
      'Message',
      'Contact',
      'Notification',
      'Setting'
    ]; //for Admin,Supervisor
    var agentPer = ['Ticket', 'Contact', 'Setting']; // for Agent

    var dataGetProfile =
        User.fromJson(jsonDecode(getProfile)); // get current profile data
    // previous user data
    //get data previous
    var localBottom = PreferenceUtils.getString("listBottomBar") ?? "";
    if (userMenu.isNotEmpty) {
      //get data from shared and decode it
      var userDecode = jsonDecode(userMenu);
      var getUserMenu = User.fromJson(userDecode);

      if (dataGetProfile == getUserMenu) {
        if (localBottom.isEmpty) {
          initialBottomBar(fullPer, agentPer);
        } else {
          var currentBottom = PreferenceUtils.getString("listBottomBar") ?? "";
          if (Authorize().isViewAddEdit('social')) {
            var finalData = handleReplaceMenu(currentBottom);
            setState(() => listBottomBar = finalData);
          } else {
            var finalData = handleReplaceMenu(currentBottom);
            setState(() => listBottomBar = finalData);
          }
        }
        return;
      }
      initialBottomBar(fullPer, agentPer);
    } else {
      initialBottomBar(fullPer, agentPer);
    }
  }

  // If it's first time logging or switching account => set BottomBar become to original
  void initialBottomBar(List<String> fullPer, List<String> agentPer) {
    if (Authorize().IsView('social')) {
      print('social1');
      PreferenceUtils.setString("listBottomBar", "$fullPer");
      String currentData = '$fullPer';
      var finalData = handleReplaceMenu(currentData);
      setState(() => listBottomBar = finalData);
    } else {
      print('social11');
      PreferenceUtils.setString("listBottomBar", "$agentPer");
      var currentData = "$agentPer";
      var finalData = handleReplaceMenu(currentData);
      setState(() => listBottomBar = finalData);
    }
  }

  //remove [ and ] of bottom bar (key)
  List<String> handleReplaceMenu(String currentData) =>
      currentData.replaceAll('[', '').replaceAll(']', '').split(', ');

  void fetchNotify() {
    var getId = locator<UserLocator>().getId();
    context.read<NotificationCubit>().fetchNotifications(id: getId);
  }

  static List<TicketOffline> parseJsonToList(String jsonString) {
    String json = '[$jsonString]';
    final parsed = jsonDecode(json);
    return List<TicketOffline>.from(
        parsed.map((userJson) => TicketOffline.fromJson(userJson)));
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
            setState(() {
              MyApp.network = NetworkStatus.connect;
              handleCreateTicket();
            });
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
    if (CallingPage.isOpening) return;
    if (SipCubit.instance.isBlockLife) return;
    print("[CHECK LifeCycleState:  $state]");
    if (Platform.isAndroid) {
      print(
          "AppLifecycleState:  $state] openFile ${SipCubit.instance.isOpenInFile}");
      if (state == AppLifecycleState.hidden &&
          !SipCubit.instance.isOpenInFile) {
        CallService.closeApp();
        // if ((SipCubit.instance.helper.registered || SipCubit.instance.helper.connecting)) {
        //   SipCubit.instance.unregister(isFromMinimizeState: true);
        // }
      } else if (state == AppLifecycleState.resumed) {
        if (SipCubit.instance.isOpenInFile) {
          SipCubit.instance.isOpenInFile = false;
          return;
        }
        if (!SipCubit.instance.helper.registered)
          CallService.registerSip(helper: SipCubit.instance.helper);
      } else if (state == AppLifecycleState.inactive) {
        if ((SipCubit.instance.helper.registered ||
                SipCubit.instance.helper.connecting) &&
            !SipCubit.instance.isOpenInFile) {
          SipCubit.instance.unregister();
        }
      }
    } else {
      if (state == AppLifecycleState.resumed) {
        if (SipCubit.instance.isOpenInFile) {
          SipCubit.instance.isOpenInFile = false;
          return;
        }
        if (!SipCubit.instance.helper.registered)
          CallService.registerSip(helper: SipCubit.instance.helper);
      } else if (state == AppLifecycleState.inactive) {
        if (SipCubit.instance.helper.registered ||
            SipCubit.instance.helper.connecting) {
          SipCubit.instance.unregister();
          return;
        }
      } else if (state == AppLifecycleState.hidden &&
          !SipCubit.instance.isOpenInFile) {
        await AppMethodChannel.instance.invokeMethod(MethodKey.closeApp);
      }
    }

    if (state == AppLifecycleState.detached) {
      PreferenceUtils.setBool('stateInternet', false);
      //Check call when open app from background
    }
  }

  void init() async {
    bool isIncomingFromPusher = await checkIncomingFlag();
    if (isIncomingFromPusher) {
      var phoneContact = PreferenceUtils.getString(PrefKey.prevCallNum);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CallingPage(
            isCallOut: true,
            from: "HOME PUSHER",
            // currCall: locator.get<CallCubit>().currCall,
            isFromPusher: isIncomingFromPusher,
            extension: phoneContact ?? "Incoming call",
            displayName: phoneContact ?? "Incoming call",
          ),
        ),
      ).whenComplete(() => CallingPageState.callCubit.disposeWave());
    } else {
      SipCubit.instance.initCubit();
    }
    //call api for chat save to isar
    initialChat();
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
      tokenPushApns =
          await AppMethodChannel.instance.invokeMethod(MethodKey.getTokenVoip);
    }
    await FirebaseTokenRepository()
        .insertToken(tokenFirebase, platformDevice, deviceId!, deviceName!,
            dataUser.agent_id, dataUser.extension,
            apnsToken: tokenPushApns)
        .then((value) => {
              print("[PUSH TOKEN TO SERVER]  ${value.toString()}"),
              PreferenceUtils.setBool("key-PushNotification", true),
            });
  }

  // initial for chat
  void initialChat() async {
    var cubit = BlocProvider.of<ChatCubit>(context);
    List.generate(PageChat.values.length, (index) async {
      log('element pagechat ${PageChat.values[index]} ::: index => $index');
      return await cubit.fetchChatFromNetwork(pageChat: PageChat.values[index]);
    });
    await cubit.fetchChatFromNetwork(
        pageChat: PageChat.facebook, indexFacebook: 1);
  }

  Future<bool> checkIncomingFlag() async {
    if (Platform.isAndroid) {
      bool isIncomingFlag =
          PreferenceUtils.getBool(PrefKey.isIncomingFromFCM) ?? false;
      return isIncomingFlag;
    } else {
      bool isIncomingFlag =
          await AppMethodChannel.instance.invokeMethod('check_flag_incoming');
      return isIncomingFlag;
    }
  }

  int selectedIndex = 0;
  bool statusCallback = false;
  Debouncer timer = Debouncer();

  void _checkPermissionEventOrder() {
    //check per event , key event: other_event//check per order , key order: order
    if (Authorize().IsView('other_event') || Authorize().IsView('order')) {
      customizeBottomBar(context);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    //hide mess and notification
    SizeScreen().init(context);
    return Builder(builder: (context) {
      return PopScope(
        canPop: false,
        child: Scaffold(
          bottomNavigationBar: ShowHideBottomBar(
            scrollController: scrollController,
            height: Platform.isIOS
                ? (SizeScreen.safeBlockVertical! * 8)
                : (SizeScreen.safeBlockVertical! * 6.8),
            child: BottomNavigationBar(
              selectedFontSize: (SizeScreen.safeBlockHorizontal! * 2.5),
              unselectedFontSize: SizeScreen.safeBlockHorizontal! * 2.5,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
              unselectedItemColor: Colors.black,
              selectedItemColor: Colors.blue,
              backgroundColor: kF4F4F4,
              items: [
                if (listBottomBar.contains('Ticket'))
                  buildIconBottom(
                      onLongPress: () {
                        if (listBottomBar[selectedIndex] != 'Ticket') return;
                        // add condition permission here : example : authorize['per']!='view' return;
                        customizeBottomBar(context);
                      },
                      label: translation(context).ticket,
                      pathIcon: 'assets/images/ticket.png'),
                if (Authorize().IsView('social'))
                  if (listBottomBar.contains('Message'))
                    buildIconBottom(
                        onLongPress: () {
                          if (listBottomBar[selectedIndex] != 'Message') return;
                          _checkPermissionEventOrder();
                        },
                        label: translation(context).message,
                        pathIcon: 'assets/images/chatt.png'),
                if (listBottomBar.contains('Event'))
                  buildIconBottom(
                      onLongPress: () {
                        if (listBottomBar[selectedIndex] != 'Event') return;
                        _checkPermissionEventOrder();
                      },
                      label: translation(context).event,
                      pathIcon: 'assets/images/calendar.png'),
                if (listBottomBar.contains('Order'))
                  buildIconBottom(
                      onLongPress: () {
                        if (listBottomBar[selectedIndex] != 'Order') return;
                        _checkPermissionEventOrder();
                      },
                      label: 'Order',
                      pathIcon: 'assets/icon/bag-shopping.png'),
                if (listBottomBar.contains('Contact'))
                  buildIconBottom(
                      onLongPress: () {
                        if (listBottomBar[selectedIndex] != 'Contact') return;
                        _checkPermissionEventOrder();
                      },
                      label: translation(context).contact,
                      pathIcon: 'assets/images/people.png'),
                if (Authorize().IsView('social'))
                  if (listBottomBar.contains('Notification'))
                    BottomNavigationBarItem(
                        activeIcon:
                            BlocBuilder<NotificationCubit, NotificationState>(
                          builder: (context, state) {
                            return Padding(
                                padding: const EdgeInsets.only(bottom: 5),
                                child: state.countUnread == 0
                                    ? Image.asset('assets/images/bell_ring.png',
                                        width:
                                            SizeScreen.safeBlockVertical! * 8,
                                        height:
                                            SizeScreen.safeBlockHorizontal! * 6)
                                    : Badge(
                                        alignment: Alignment.topCenter,
                                        offset: const Offset(8, -4),
                                        backgroundColor: kredAccent,
                                        label: Text('${state.countUnread}'),
                                        child: Image.asset(
                                            'assets/images/bell_ring.png',
                                            width:
                                                SizeScreen.safeBlockVertical! *
                                                    8,
                                            height: SizeScreen
                                                    .safeBlockHorizontal! *
                                                6)));
                          },
                        ),
                        label: translation(context).notification,
                        icon: BlocConsumer<TicketsCubit, TicketsState>(
                            listener: (context, state) {
                          timer.run(() {
                            try {
                              context
                                  .read<NotificationCubit>()
                                  .fetchNotifications(
                                      id: locator.get<UserLocator>().getId());
                            } catch (_) {}
                          }, milisecon: 3000);
                        }, builder: (context, state) {
                          return BlocBuilder<NotificationCubit,
                              NotificationState>(builder: (context, state) {
                            return state.countUnread == 0
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: Image.asset(
                                        'assets/images/bell_ring.png',
                                        width:
                                            SizeScreen.safeBlockVertical! * 8,
                                        height:
                                            SizeScreen.safeBlockHorizontal! *
                                                6))
                                : Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: Badge(
                                        alignment: Alignment.topCenter,
                                        offset: const Offset(8, -4),
                                        backgroundColor: kredAccent,
                                        label: Text('${state.countUnread}'),
                                        child: Image.asset(
                                            'assets/images/bell_ring.png',
                                            width:
                                                SizeScreen.safeBlockVertical! *
                                                    8,
                                            height: SizeScreen
                                                    .safeBlockHorizontal! *
                                                6)));
                          });
                        })),
                if (listBottomBar.contains('Setting'))
                  buildIconBottom(
                      onLongPress: () {
                        if (listBottomBar[selectedIndex] != 'Setting') return;
                        customizeBottomBar(context);
                      },
                      label: translation(context).settings,
                      pathIcon: 'assets/images/settings.png'),
              ],
              currentIndex: selectedIndex,
              onTap: (index) {
                setState(() => selectedIndex = index);
                log('selectedIndex $selectedIndex');
                log('listBottomBar $listBottomBar');
              },
            ),
          ),
          body: BlocListener<SipCubit, SipState>(
            listener: (context, state) async {
              if (state is SipIncomingCallState) {
                print("SipInCommingCall state in HomeScreen");
                var itemCall = state.call;
                Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CallingPage(
                                from: 'INCOMING STATE',
                                isCallOut: false,
                                currCall: itemCall,
                                extension: itemCall.remote_identity!,
                                displayName: itemCall.remote_identity!)))
                    .whenComplete(
                        () => CallingPageState.callCubit.disposeWave());
              }
            },
            child: _buildBody(),
          ),
        ),
      );
    });
  }

  String? selectedEvent;
  String? selectedOrder;

  // List of items in our dropdown menu
  var listOption = ['Ghim', 'Ẩn'];

  void customizeBottomBar(BuildContext context) {
    var colorBr = '252526'.HexToColor();
    showModalBottomSheet(
        backgroundColor: colorBr,
        context: context,
        builder: (context) => SizedBox(
            height: 120.0,
            child: Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: GestureDetector(
                  onTap: () {
                    {
                      Navigator.pop(context);
                      showDialog(
                          context: context,
                          builder: (context) => Dialog(
                              backgroundColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: Stack(children: [
                                Container(
                                    margin: const EdgeInsets.only(
                                        top: 13.0, right: 12.0, left: 12.0),
                                    padding: const EdgeInsets.only(top: 10),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.rectangle,
                                        borderRadius:
                                            BorderRadius.circular(16.0)),
                                    child: SizedBox(
                                        width: double.infinity,
                                        child: StatefulBuilder(
                                            builder: (context, setState) =>
                                                Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 10.0,
                                                                  bottom: 10),
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                  translation(
                                                                          context)
                                                                      .customizeTab,
                                                                  style: TextStyleCustom.titleMedium(
                                                                      context,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500)),
                                                              const SizedBox(
                                                                  height: 10),
                                                              const Divider(
                                                                  thickness: 1,
                                                                  endIndent: 10,
                                                                  indent: 10),
                                                            ],
                                                          )),
                                                      _buildPinEvent(
                                                          context, setState),
                                                      Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 15),
                                                          child: _buildPinOrder(
                                                              context,
                                                              setState)),
                                                      const SizedBox(height: 20)
                                                    ])))),
                                Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: const CircleAvatar(
                                            minRadius: 14,
                                            backgroundColor: Colors.red,
                                            child: Icon(Icons.close))))
                              ]))).whenComplete(() => setState(() {}));
                    }
                  },
                  child: Column(
                    children: [
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                                child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Card(
                                        color: '4D4D4D'.HexToColor(),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        child: Container(
                                            padding: const EdgeInsets.all(8.0),
                                            child: const Row(children: [
                                              SizedBox(width: 10),
                                              Icon(Icons.settings_suggest_sharp,
                                                  color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('Tuỳ chỉnh thanh tab',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w500))
                                            ])))))
                          ]),
                    ],
                  ),
                ))));
  }

  Row _buildPinEvent(BuildContext context, StateSetter setState) {
    bool isAgent = Authorize().IsView('social');
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // const Icon(Icons.calendar_month, size: 18),
        Container(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Row(children: [
            Image.asset('assets/icon/calendar.png',
                color: Colors.black54, width: 24.0, height: 24.0),
            Container(
                padding: const EdgeInsets.only(left: 4.0, right: 14),
                child: Text(translation(context).event,
                    style: TextStyleCustom.labelLarge(context,
                        fontWeight: FontWeight.w500))),
          ]),
        ),
        SizedBox(
          width: 130,
          child: DropdownButton2(
            underline: const SizedBox(),
            // buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(width: 0.2)),
            // dropdownPadding: EdgeInsets.zero,
            // buttonHeight: 30,
            // dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            hint: Text(
              selectedEvent ?? "-${translation(context).choose}-",
              style: const TextStyle(fontSize: 14),
            ),
            value: selectedEvent,
            isDense: true,
            // icon: const Icon(Icons.keyboard_arrow_down),
            items: listOption.map((String items) {
              return DropdownMenuItem(
                value: items,
                child: Text(
                  items,
                  style: const TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() => selectedEvent = newValue);
              if (selectedEvent == 'Ghim') {
                if (listBottomBar.contains('Event')) {
                  MySnackBar.showSnackBar(context,
                      title: 'Event đã tồn tại', color: kredAccent);
                  Navigator.pop(context);
                  return;
                }
                if (isAgent) {
                  setState(() => listBottomBar.insert(2, 'Event'));
                } else {
                  setState(() => listBottomBar.insert(1, 'Event'));
                }
                PreferenceUtils.setString('listBottomBar', '$listBottomBar');
                Navigator.pop(context);
                MySnackBar.showSnackBar(context,
                    title: 'Ghim Event thành công', color: kThemeApp);
              } else {
                //handle get index and remove
                int index = listBottomBar.indexOf('Event');
                if (index == -1) {
                  MySnackBar.showSnackBar(context,
                      title: 'Event chưa được ghim', color: kredAccent);
                } else {
                  setState(() => listBottomBar.removeAt(index));
                  PreferenceUtils.setString('listBottomBar', '$listBottomBar');
                  MySnackBar.showSnackBar(context,
                      title: 'Ẩn Event thành công', color: kThemeApp);
                }
                Navigator.pop(context);
              }
            },
          ),
        ),
      ],
    );
  }

  Row _buildPinOrder(BuildContext context, StateSetter setState) {
    bool isAgent = Authorize().IsView('social');
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Row(
            children: [
              Image.asset('assets/icon/bag-shopping.png',
                  width: 24.0, height: 24.0),
              Container(
                  padding: const EdgeInsets.only(left: 4.0, right: 14),
                  child: Text(translation(context).order,
                      style: TextStyleCustom.labelLarge(context,
                          fontWeight: FontWeight.w500))),
            ],
          ),
        ),
        SizedBox(
          width: 130,
          child: DropdownButton2(
            // buttonHeight: 30,
            underline: const SizedBox(),
            // buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(width: 0.2)),
            // dropdownPadding: EdgeInsets.zero,
            // dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            hint: Text(
              selectedOrder ?? "-${translation(context).choose}-",
              style: const TextStyle(fontSize: 14),
            ),
            value: selectedOrder,
            isDense: true,
            // icon: const Icon(Icons.keyboard_arrow_down),
            items: listOption.map((String items) {
              return DropdownMenuItem(
                value: items,
                child: Text(items, style: const TextStyle(fontSize: 14)),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                selectedOrder = newValue!;
              });
              if (selectedOrder == 'Ghim') {
                if (listBottomBar.contains('Order')) {
                  MySnackBar.showSnackBar(context,
                      title: 'Order đã tồn tại', color: kredAccent);
                  Navigator.pop(context);
                  return;
                }

                int index = listBottomBar.indexOf('Event');
                if (index == -1) {
                  if (isAgent) {
                    setState(() => listBottomBar.insert(2, 'Order'));
                  } else {
                    setState(() => listBottomBar.insert(1, 'Order'));
                  }
                } else {
                  setState(() => listBottomBar.insert(index + 1, 'Order'));
                }
                //saved local
                PreferenceUtils.setString('listBottomBar', '$listBottomBar');
                MySnackBar.showSnackBar(context,
                    title: 'Ghim Order thành công', color: kThemeApp);
                Navigator.pop(context);
              } else {
                //handle get index and remove
                // bool isAgent = Authorize().IsView('social');
                // if (isAgent) {
                int index = listBottomBar.indexOf('Order');
                if (index == -1) {
                  MySnackBar.showSnackBar(context,
                      title: 'Order chưa được ghim', color: kredAccent);
                  Navigator.pop(context);
                  return;
                }
                setState(() => listBottomBar.removeAt(index));
                PreferenceUtils.setString('listBottomBar', '$listBottomBar');
                MySnackBar.showSnackBar(context,
                    title: 'Ẩn Order thành công', color: kThemeApp);
                Navigator.pop(context);
                // } else {}
              }
            },
          ),
        ),
      ],
    );
  }

  InkWell buildButtonCustomBottomBar(
      {Widget icon = const SizedBox(),
      String title = '',
      VoidCallback? onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        onTap!();
      },
      child: Ink(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(width: 0.5, color: Colors.grey)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [icon, const SizedBox(width: 8), Text(title)],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem buildIconBottom(
      {String label = '', String pathIcon = '', Function? onLongPress}) {
    var width = SizeScreen.safeBlockVertical! * 8;
    var height = SizeScreen.safeBlockHorizontal! * 6;
    return BottomNavigationBarItem(
        activeIcon: GestureDetector(
            onLongPress: () {
              if (kDebugMode) if (onLongPress != null) onLongPress();
            },
            child: Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Image.asset(pathIcon,
                    color: kBlueColor, width: width, height: height))),
        label: label,
        icon: GestureDetector(
            onLongPress: () {
              if (kDebugMode) if (onLongPress != null) onLongPress();
            },
            child: Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Image.asset(pathIcon, width: width, height: height))));
  }

  //check selected Index in list BottomBar
  bool isHideBottom(String label) => listBottomBar[selectedIndex] == label;

  _buildBody() {
    bool isAgent = Authorize().IsView('social');
    if (isAgent == false) {
      if (isHideBottom('Ticket')) {
        return TicketScreen(scrollController: scrollController);
      } else if (isHideBottom('Contact')) {
        return ContactScreen(scrollController: scrollController);
      } else if (isHideBottom('Order')) {
        return ScreenOrder(scrollController: scrollController);
      } else if (isHideBottom('Event')) {
        return ScreenEvent(scrollController: scrollController);
      } else if (isHideBottom('Setting')) {
        return SettingScreen(scrollController: scrollController);
      }
    } else {
      if (isHideBottom('Ticket')) {
        return TicketScreen(scrollController: scrollController);
      } else if (isHideBottom('Message')) {
        return ChatsScreen(scrollController: scrollController);
      } else if (isHideBottom('Contact')) {
        return ContactScreen(scrollController: scrollController);
      } else if (isHideBottom('Order')) {
        return ScreenOrder(scrollController: scrollController);
      } else if (isHideBottom('Event')) {
        return ScreenEvent(scrollController: scrollController);
      } else if (isHideBottom('Notification')) {
        return NotifiScreen(controllerScroll: scrollController);
      } else if (isHideBottom('Setting')) {
        return SettingScreen(scrollController: scrollController);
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

  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    // TODO: implement didChangeViewFocus
  }

  @override
  void handleCancelBackGesture() {
    // TODO: implement handleCancelBackGesture
  }

  @override
  void handleCommitBackGesture() {
    // TODO: implement handleCommitBackGesture
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    // TODO: implement handleStartBackGesture
    throw UnimplementedError();
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    // TODO: implement handleUpdateBackGestureProgress
  }
}
