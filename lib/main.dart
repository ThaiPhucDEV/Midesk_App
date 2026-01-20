import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/home/home_state.dart';
import 'package:midesk/bloc/order/order_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/repositories/call_repository.dart';
import 'package:midesk/repositories/order_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_order.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/libs/dart_sip/src/constants.dart';
import 'package:midesk/service/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/utils/app_method_channel.dart';
import 'package:mitek_callkeep/mitek_callkeep.dart';
import 'package:uuid/uuid.dart';

import 'bloc/call/cubit.dart';
import 'bloc/close_chat/close_chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/sip/cubit.dart';
import 'network/api_provider/ticket_api.dart';
import 'screen/chat/chat_screen.dart';

class ListenRejectCallSip implements MiFoneHelperListener {
  MiFoneHelper helper;
  late Timer _timer;
  Call? _call;

  ListenRejectCallSip(this.helper) {
    _timer = Timer.periodic(
      const Duration(seconds: androidTimeOutAwaitCall),
      (timer) {
        if (_call == null) {
          helper.unregister(true);
        }
        _timer.cancel();
      },
    );
  }

  @override
  void callStateChanged(Call call, CallState state) {
    print("CallState reject call: ${state.state}");
    if (state.state == CallStateEnum.PROGRESS) {
      _call = call;
      call.hangup({"cause": Causes.BUSY, "status_code": 486});
    } else if (state.state == CallStateEnum.FAILED) {
      helper.unregister(true);
    }
  }

  @override
  void registrationStateChanged(RegistrationState state) {}

  @override
  void onNewMessage(MiFoneMessageRequest msg) {}

  @override
  void onNewNotify(Notify ntf) {}

  @override
  void transportStateChanged(TransportState state) {}
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();
  await PreferenceUtils.init(isFromPusher: true);
  await initializeDateFormatting();
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Map<String, dynamic> data = message.data;
  Map<String, dynamic> dataMessageRaw = message.toMap();
  print("Raw message: $dataMessageRaw");
  String type = data['type'];
  if (type == "logout") {
    return;
  }
  if (type == "endcall") {
    await CallKeep.instance.endAllCalls();
    final callKeepBaseConfig = CallKeepBaseConfig(
      appName: 'MiDesk',
      androidConfig: CallKeepAndroidConfig(
        logo: 'mipmap/ic_launcher',
        accentColor: "#FF006766",
        notificationIcon: 'mipmap/ic_launcher',
      ),
      iosConfig: CallKeepIosConfig(
          iconName: 'Icon',
          maximumCallGroups: 1,
          handleType: CallKitHandleType.generic),
    );
    var uuid = const Uuid().v4();
    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: uuid,
      contentTitle:
          PreferenceUtils.getString(PrefKey.prevDisplayName) ?? 'Unknow',
      hasVideo: false,
      handle: PreferenceUtils.getString(PrefKey.prevCallNum) ?? 'Unknow',
      callerName:
          PreferenceUtils.getString(PrefKey.prevDisplayName) ?? 'Unknow',
      extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.showMissCallNotification(config);
    return;
  }
  if (type == "alert") {
    String callId = data['call-id'];
    CallRepository.init();
    bool isActiveCall = await CallRepository.instance.checkActiveCall(callId);
    print("isActiveCall $isActiveCall");
    if (!isActiveCall) return;
    String callNum = data['call-num'];
    String displayName = callNum;
    await PreferenceUtils.setString(PrefKey.prevCallNum, callNum);
    await PreferenceUtils.setString(PrefKey.prevDisplayName, displayName);

    final callKeepBaseConfig = CallKeepBaseConfig(
      appName: 'MiDesk',
      androidConfig: CallKeepAndroidConfig(
        logo: 'mipmap/ic_launcher',
        accentColor: "#FF006766",
        notificationIcon: 'mipmap/ic_launcher',
      ),
      iosConfig: CallKeepIosConfig(
        iconName: 'Icon',
        maximumCallGroups: 1,
        handleType: CallKitHandleType.generic,
      ),
    );
    var uuid = const Uuid().v4();
    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: uuid,
      duration: timeOutCall.toDouble(),
      contentTitle: displayName,
      hasVideo: false,
      handle: callNum,
      callerName: displayName,
      extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.displayIncomingCall(config);
    await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, true);
    CallKeep.instance.onEvent.listen((event) async {
      print("CK EVENT: ${event?.type}");
      if (event == null) return;
      switch (event.type) {
        case CallKeepEventType.callAccept:
          await PreferenceUtils.setString(PrefKey.callId, callId);
          await PreferenceUtils.setBool(PrefKey.isAnswerCall, true);
          break;
        case CallKeepEventType.callDecline:
          await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
          bool isOk = await CallRepository.instance.pushEndCallRemain(callId);
          if (!isOk) return;
          MiFoneHelper helper = MiFoneHelper();
          helper.addMiFoneHelperListener(ListenRejectCallSip(helper));
          CallService.registerSip(helper: helper);
          break;
        case CallKeepEventType.callTimedOut:
        case CallKeepEventType.callEnded:
          await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
          break;
        default:
          break;
      }
    });
  }
}

String locateCurrent = '';

Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  AppMethodChannel.init();
  // await SingletonService().
  await SingletonService().setupLocator();
  await PreferenceUtils.init();
  await dotenv.load(fileName: ".env");
  CallRepository.init();
  Bloc.observer = MyBlocObserver();
  await Firebase.initializeApp();
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  IsarService().openDB();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  //custom error widget
  errorWidget();

  runApp(
    MultiRepositoryProvider(
        providers: [
          RepositoryProvider(create: (context) => UserRepository()),
          RepositoryProvider(create: (context) => TicketRepository()),
          RepositoryProvider(create: (context) => NotificationRepo()),
          RepositoryProvider(create: (context) => SeemoreRepository()),
          RepositoryProvider(create: (context) => ChatRepository()),
          RepositoryProvider(create: (context) => OrderRepository()),
        ],
        child: MultiBlocProvider(providers: [
          BlocProvider<TicketsCubit>(
            create: (context) =>
                TicketsCubit(context.read<TicketRepository>(), SocketChat()),
            child: const MyApp(),
          ),
          BlocProvider<AuthenticationBloc>(create: (context) {
            // return AuthenticationBloc(
            // userRepository: context.read<UserRepository>());
            return AuthenticationBloc(
                userRepository: context.read<UserRepository>())
              ..add(AuthenticationInited());
          })
        ], child: SafeArea(child: const MyApp()))),
  );
}

errorWidget() {
  return ErrorWidget.builder = (details) => Container(
        alignment: Alignment.center,
        child: Text(
          "${details.exception}",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14),
        ),
      );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }

  static String checkConnect = '';
  static NetworkStatus network = NetworkStatus.connect;

  static String displayNameDrag = '';
  @override
  State<StatefulWidget> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp>
    with WidgetsBindingObserver
    implements ObserveTimer, MiFoneHelperListener {
  // late AuthenticationBloc authenBloc;
  // DioHttpProvider api = DioHttpProvider();
  final _firebase = FireBaseService();
  final userRepository = UserRepository();
  final customersRepo = ContactsRepo();
  final ticketRepo = TicketRepository();
  final socketChat = SocketChat();
  final seemoreRepo = SeemoreRepository();
  // late TicketsCubit cubitTickets;

  Offset _offset = const Offset(100, 100); // Vị trí ban đầu

  var overlayEntry;
  void showGlobalOverlay(BuildContext context) {
    final overlay = Overlay.of(context);
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: _offset.dx,
        top: _offset.dy,
        child: Draggable(
          feedback: _buildMovableWidget(context),
          childWhenDragging: Container(),
          onDragEnd: (details) {
            final screenSize = MediaQuery.of(context).size;
            double widgetSize = 250.0; // Kích thước của widget giả định
            setState(() {
              // Giới hạn vị trí của widget trong màn hình
              // Đảm bảo widget không ra khỏi các cạnh màn hình
              _offset = Offset(
                details.offset.dx.clamp(0.0, screenSize.width - widgetSize),
                details.offset.dy.clamp(0.0, screenSize.height - widgetSize),
              );
              // Cập nhật vị trí mới của overlay .// Yêu cầu build lại overlay
              overlayEntry?.markNeedsBuild();
            });
          },
          child: _buildMovableWidget(context),
        ),
      ),
    );
    overlay.insert(overlayEntry); // Để tự động xóa overlay sau 3 giây
  }

  void _removeOverlay() {
    if (overlayEntry != null) {
      print('overplay !=null');
      overlayEntry!.remove();
    } else {
      print('overplay null');
    }
  }

  Widget _buildMovableWidget(BuildContext context) {
    bool isEnableSpeaker = CallingPageState.callCubit.isEnableSpeaker;
    return DefaultTextStyle(
      style: const TextStyle(),
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
            color: Colors.black87, borderRadius: BorderRadius.circular(16.0)),
        // height: 60.0,
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Material(
                  color: Colors.black12,
                  child: IconButton(
                    onPressed: () {
                      SipCubit.listContextTransfer.add(1);
                      BlocProvider.of<HomeCubit>(context)
                          .showDragCall('hidden');
                      print("PUSH DRAGGABLE: ${callCubit.currCall}");
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => CallingPage(
                                  durationString: timerDuration,
                                  backScreen: true,
                                  from: "DRAG",
                                  isCallOut: callCubit.isCallOut,
                                  extension: callCubit.remoteTarget,
                                  displayName: callCubit.remoteTarget,
                                  isFromPusher: false,
                                  currCall: callCubit.currCall)));
                    },
                    icon: const Icon(
                      Icons.zoom_out_map,
                      color: Colors.white,
                    ),
                  ),
                ),
                // const Icon(null),
              ],
            ),
            const SizedBox(width: 4.0),
            Container(
              constraints:
                  const BoxConstraints(maxWidth: 100.0, minWidth: 80.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(MyApp.displayNameDrag,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                      maxLines: 1),
                  const SizedBox(height: 5.0),
                  Text(timerDuration,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 12.0)),
                ],
              ),
            ),
            const SizedBox(width: 5.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                    margin: const EdgeInsets.only(right: 8.0),
                    height: 45,
                    width: 45,
                    child: Card(
                        color: Colors.redAccent,
                        shape: const CircleBorder(),
                        child: IconButton(
                            splashRadius: 20,
                            iconSize: 16.0,
                            onPressed: () =>
                                CallingPageState.callCubit.cancelCall(),
                            icon:
                                const Icon(Icons.call, color: Colors.white)))),
                SizedBox(
                    height: 45,
                    width: 45,
                    child: Card(
                        color: isEnableSpeaker ? Colors.green : Colors.grey,
                        shape: const CircleBorder(),
                        child: IconButton(
                            splashRadius: 20,
                            iconSize: 16.0,
                            onPressed: () =>
                                CallingPageState.callCubit.toggleSpeaker(),
                            icon: Icon(
                                isEnableSpeaker
                                    ? Icons.volume_up
                                    : Icons.volume_down,
                                color: Colors.white)))),
              ],
            )
          ],
        ),
      ),
    );
  }

  Timer? timer;
  TicketAPI api = TicketAPI();
  var _locale = const Locale('en');
  ScrollController scrollController = ScrollController();
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

  setLocale(Locale locale) {
    setState(() {
      _locale = locale;
      locateCurrent = locale.languageCode;
    });
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    print("[CHECK LifeCycleState stateInternet:  $state]");
    if (state == AppLifecycleState.detached) {
      PreferenceUtils.setBool('stateInternet', false);
      var checkState = PreferenceUtils.getBool('stateInternet') ?? false;
      print("[CHECK LifeCycleState stateInternet:  $checkState]");
      //Check call when open app from background
    }
  }

  @override
  void didChangeDependencies() {
    getLocale().then((locale) => {setLocale(locale)});
    super.didChangeDependencies();
  }

  @override
  void initState() {
    _firebase.init();
    super.initState();
    SipCubit.initial();
    callCubit = locator.get<CallCubit>();
    // CallCubit.observers.add(this);
    PreferenceUtils.setBool('stateInternet', false);
    listenConnect();
    WidgetsBinding.instance.addObserver(this);
    // authenBloc = context.read<AuthenticationBloc>();
    // authenBloc.add(AuthenticationInited());
    SipCubit.instance.helper.addMiFoneHelperListener(this);
  }

  void listenConnect() async {
    InternetConnectionChecker().onStatusChange.listen(
      (InternetConnectionStatus status) {
        switch (status) {
          case InternetConnectionStatus.connected:
            log('có internet');
            setState(() => MyApp.network = NetworkStatus.connect);
            bool data = PreferenceUtils.getBool('stateInternet') ?? false;
            (data)
                ? _showAlertNetwork()
                : PreferenceUtils.setBool('stateInternet', true);
            break;
          case InternetConnectionStatus.disconnected:
            log('không có internet');
            setState(() {
              MyApp.network = NetworkStatus.disconnect;
              _showAlertNetwork();
            });
            break;
        }
      },
    );
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: waitForMs), function);
  }

  late CallCubit callCubit;

  _showAlertNetwork() async {
    print('có internet main');
    String hasConnect = "has internet";
    String noConnect = "no internet";
    ScaffoldMessenger.of(
            locator<NavigationService>().navigatorKey.currentContext!)
        .showSnackBar(
      SnackBar(
        // behavior: SnackBarBehavior.floating,
        backgroundColor:
            NetworkStatus.connect == MyApp.network ? kThemeApp : kredAccent,
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NetworkStatus.connect == MyApp.network
                ? const Icon(Icons.wifi)
                : const Icon(Icons.wifi_off),
            const SizedBox(width: 8.0),
            SizedBox(
              width: 300,
              child: Text(
                NetworkStatus.connect == MyApp.network
                    ? FunctionCommon.getAlert(hasConnect)
                    : FunctionCommon.getAlert(noConnect),
                maxLines: 2,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>(
              create: (context) => HomeCubit(),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<TicketsCubit>(
              create: (context) => TicketsCubit(ticketRepo, socketChat),
              child: const HomeScreen()),
          BlocProvider<ShowHideBottomCubit>(
              create: (context) => ShowHideBottomCubit(),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<TicketDetailCubit>(
              create: (context) =>
                  TicketDetailCubit(ticketRepo, seemoreRepo, socketChat),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ChatCubit>(
              create: (context) => ChatCubit(SocketChat()),
              child: ChatsScreen()),
          // BlocProvider<ChatPageCubit>(create: (context) => ChatPageCubit(SocketChat(), ChatRepository(), ticketRepo)),
          BlocProvider<ContactsCubit>(
              create: (context) => ContactsCubit(customersRepo),
              child: ContactScreen()),
          BlocProvider<SettingCubit>(
              create: (context) => SettingCubit(SettingRepo()),
              child: ContactScreen()),
          // BlocProvider<NotificationCubit>(create: (context) => NotificationCubit(notifiRepo, socketChat)),
          BlocProvider<NotificationCubit>(
              create: (context) => NotificationCubit(
                  context.read<NotificationRepo>(), socketChat),
              child: const HomeScreen()),
          BlocProvider<TicketNewCubit>(
              create: (context) => TicketNewCubit(
                  ticketRepo: context.read<TicketRepository>(),
                  socket: socketChat),
              child: ScreenNewTicket(newContact: const Contact.empty())),
          BlocProvider<ChatCubit>(
              create: (context) => ChatCubit(SocketChat()),
              child: TicketScreen()),
          BlocProvider<CloseChatCubit>(
              create: (context) => CloseChatCubit(ticketRepo, socketChat),
              child: ScreenCloseChat()),
          BlocProvider<ContactNewCubit>(
              create: (context) => ContactNewCubit(customersRepo),
              child: const ScreenNewContact()),
          BlocProvider<ChartCubit>(
              create: (context) => ChartCubit(SettingRepo())),
          BlocProvider<TicketNewCubit>(
              create: (context) =>
                  TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat),
              child: const HomeScreen()),
          BlocProvider<OrderCubit>(
              create: (context) => OrderCubit(),
              child: ScreenOrder(scrollController: scrollController)),
          BlocProvider<CallCubit>(create: (context) => callCubit),
          BlocProvider<SipCubit>(
              create: (context) => SipCubit.instance, child: const MyApp()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          child: MaterialApp(
            navigatorObservers: [routeObserver],
            onGenerateRoute: AppRoute().generateRoute,
            debugShowCheckedModeBanner: false,
            navigatorKey: locator<NavigationService>().navigatorKey,
            theme: ThemeData(
                useMaterial3: false,
                textTheme: const TextTheme(
                    displayMedium: TextStyle(color: Colors.red),
                    bodyLarge: TextStyle(color: Colors.black)),
                appBarTheme: const AppBarTheme(color: kThemeApp),
                fontFamily: 'Rubik',
                primarySwatch: Colors.blueGrey),
            // theme: ThemeData(),
            // darkTheme: ThemeData.dark(), MODE follow system device
            themeMode: ThemeMode.system,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: _locale,
            home: BlocConsumer<HomeCubit, HomeState>(
              listener: (context, state) {
                (state.message == 'show')
                    ? showGlobalOverlay(context)
                    : _removeOverlay(); // if (state.message == 'hidden')
                // if (state.message == 'hidden')
              },
              // listenWhen: (previous, current) => current.status == StatusHome.loaded,
              builder: (context, state) {
                // print('state builder ${state.status}');
                bool keyButton =
                    PreferenceUtils.getBool('addButtonCall') ?? false;
                log('keyButton main:: $keyButton');
                BlocProvider.of<HomeCubit>(context)
                    .updateStateButton(keyButton);
                return BlocBuilder<AuthenticationBloc, AuthenticationState>(
                    builder: (context, state) {
                  switch (state.page) {
                    case AuthenticationPage.intro:
                      return IntroPage(userRepository: userRepository);
                    case AuthenticationPage.login:
                      return LoginScreen(userRepository: userRepository);
                    case AuthenticationPage.main:
                      return const HomeScreen();
                  }
                });
              },
            ),
          ),
        ));
  }

  @override
  void onDurationTimer(String timer) {
    // setState(() {
    //   // timerDuration = timer;
    // });
  }

  @override
  void callStateChanged(Call call, CallState state) {
    print("call in main:: ${state.state}");
    var naviKey = locator<NavigationService>().navigatorKey.currentContext;
    if (state.state == CallStateEnum.ACCEPTED) {
      startTimer();
    } else if (state.state == CallStateEnum.ENDED) {
      startTimer(stop: true);
      // SipCubit.instance.helper.removeMiFoneHelperListener(this);
    }
    // TODO: implement callStateChanged
  }

  @override
  void onNewMessage(MiFoneMessageRequest msg) {
    // TODO: implement onNewMessage
  }

  @override
  void onNewNotify(Notify ntf) {
    // TODO: implement onNewNotify
  }
  String timerDuration = '00:00';
  int countTime = 0;
  Timer? _timer;
  void startTimer({bool stop = false}) {
    if (stop) {
      setState(() {
        timerDuration = '00:00';
        countTime = 0;
        _timer?.cancel();
      });
      print('stop:: $stop $timerDuration countTime:: $countTime');
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countTime++;
      int m = countTime ~/ 60;
      int s = countTime % 60;
      String durationString = '${(m < 10) ? '0$m' : m}:${(s < 10) ? '0$s' : s}';
      setState(() => timerDuration = durationString);
      print('timerDuration $timerDuration');
    });
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    // TODO: implement registrationStateChanged
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }
}
