import 'dart:convert';

import 'package:midesk/constants.dart';
import 'package:midesk/libs/dart_sip/src/constants.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/app_method_channel.dart';
import 'package:mitek_callkeep/mitek_callkeep.dart';
import 'package:uuid/uuid.dart';

import 'bloc/chat_bloc/page/chat_page_cubit.dart';
import 'bloc/close_chat/close_chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'libs/dart_sip/src/mifone_helper.dart';
import 'model/home/contacts/contact.dart';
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
  void registrationStateChanged(RegistrationState state) {
    print("RegistrationState reject call: ${state.state}");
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
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  AppMethodChannel.init();
  await PreferenceUtils.init(isFromPusher: true);
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  Map<String, dynamic> data = message.data;
  Map<String, dynamic> dataMessageRaw = message.toMap();
  print("Raw message: $dataMessageRaw");
  String type = data['type'];
  if (type == "logout") {
    // Logout
    return;
  }
  if (type == "endcall") {
    await PreferenceUtils.setBool(PrefKey.isEndCallFromFCM, true);
    await CallKeep.instance.endAllCalls();
    final callKeepBaseConfig = CallKeepBaseConfig(
      appName: 'MiDesk',
      androidConfig: CallKeepAndroidConfig(
        logo: 'mipmap/ic_launcher',
        accentColor: "#FF006766",
        notificationIcon: 'mipmap/ic_launcher',
      ),
      iosConfig: CallKeepIosConfig(
          iconName: 'Icon', maximumCallGroups: 1, handleType: CallKitHandleType.generic),
    );
    var uuid = const Uuid().v4();
    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: uuid,
      contentTitle: PreferenceUtils.getString(PrefKey.prevDisplayName) ?? 'Unknow',
      hasVideo: false,
      handle: PreferenceUtils.getString(PrefKey.prevCallNum) ?? 'Unknow',
      callerName: PreferenceUtils.getString(PrefKey.prevDisplayName) ?? 'Unknow',
      extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.showMissCallNotification(config);
    return;
  }
  if (type == "incoming") {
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
      contentTitle: displayName,
      hasVideo: false,
      handle: callNum,
      callerName: displayName,
      extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.displayIncomingCall(config);
    await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, true);
    CallKeep.instance.onEvent.listen((event) async {
      if (event == null) return;
      switch (event.type) {
        case CallKeepEventType.callAccept:
          await PreferenceUtils.setBool(PrefKey.isAnswerCall, true);
          break;
        case CallKeepEventType.callDecline:
          if (PreferenceUtils.getBool(PrefKey.isEndCallFromFCM) ?? false) {
            await PreferenceUtils.setBool(PrefKey.isEndCallFromFCM, false);
            await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
            return;
          }
          await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
          print("DECLINED =========================================");
          MiFoneHelper helper = MiFoneHelper();
          helper.addMiFoneHelperListener(ListenRejectCallSip(helper));
          SipInfo sipInfo = DecryptionUtil.getSipInfo()!;
          String sipProxy = sipInfo.proxy;
          String port = sipInfo.port;
          String ext = sipInfo.extension;
          String password = sipInfo.password;
          String domain = sipInfo.domain;
          UaSettings settings = UaSettings();
          settings.webSocketUrl = "wss://$sipProxy:$port/wss";
          final Map<String, String> wsExtraHeaders = {
            'Origin': 'https://$sipProxy',
            'Host': '$sipProxy:$port'
          };
          settings.domain = domain;
          settings.webSocketSettings.extraHeaders = wsExtraHeaders;
          settings.webSocketSettings.allowBadCertificate = true;
          settings.uri = "sip:$ext@$domain";
          settings.authorizationUser = ext;
          settings.password = password;
          settings.displayName = ext;
          settings.userAgent = 'MiDesk App';
          settings.dtmfMode = DtmfMode.RFC2833;
          helper.start(settings);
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
  String? parseData = DecryptionUtil.DecryptAES(
      "ermstBZdyVCHBSWgofQXkRbTIJ82h+89ab5vYGxBrJRnmD+3GpxuAx9egjHpeYfzhRUMcBB9rerzXHrYD4Vvbp7bkuXjomRNd/w3MB06ziFTB+q4UxTkSGOE3CjKPTlK2PuQos4Ky581KI/rkNOaEcpcIC/5UfYdW/YwskGWvhg=");
  // if (parseData == null) return null;
  Map<String, dynamic> decodedData = jsonDecode(parseData ?? "");
  print("decodedData: $decodedData");
  await PreferenceUtils.init();
  await dotenv.load(fileName: ".env");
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
  runApp(MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => UserRepository()),
        RepositoryProvider(create: (context) => TicketRepository()),
        RepositoryProvider(create: (context) => NotificationRepo()),
        RepositoryProvider(create: (context) => SeemoreRepository()),
        RepositoryProvider(create: (context) => ChatRepository()),
      ],
      child: MultiBlocProvider(providers: [
        BlocProvider<TicketsCubit>(
            create: (context) => TicketsCubit(TicketRepository(), SocketChat()), child: MyApp()),
        BlocProvider<AuthenticationBloc>(create: (context) {
          // return AuthenticationBloc(
          // userRepository: context.read<UserRepository>());
          return AuthenticationBloc(userRepository: context.read<UserRepository>())
            ..add(AuthenticationInited());
        })
      ], child: MyApp())));
}

class MyApp extends StatefulWidget {
  MyApp({Key? key}) : super(key: key);

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }

  static String checkConnect = '';
  static NetworkStatus network = NetworkStatus.connect;

  @override
  State<StatefulWidget> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // late AuthenticationBloc authenBloc;
  // DioHttpProvider api = DioHttpProvider();
  final _firebase = FireBaseService();
  final userRepository = UserRepository();
  final ticketRepo = TicketRepository();
  final customersRepo = ContactsRepo();
  final seemoreRepo = SeemoreRepository();
  final notifiRepo = NotificationRepo();
  final socketChat = SocketChat();
  // late TicketsCubit cubitTickets;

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

  bool isIncomingFlag = false;

  @override
  void initState() {
    _firebase.init();
    super.initState();
    PreferenceUtils.setBool('stateInternet', false);
    listenConnect();
    WidgetsBinding.instance.addObserver(this);
    isIncomingFlag = PreferenceUtils.getBool(PrefKey.isIncomingFromFCM) ?? false;
    if (isIncomingFlag) {}
    // authenBloc = context.read<AuthenticationBloc>();
    // authenBloc.add(AuthenticationInited());
  }

  void listenConnect() async {
    InternetConnectionChecker().onStatusChange.listen(
      (InternetConnectionStatus status) {
        switch (status) {
          case InternetConnectionStatus.connected:
            print('có internet');
            setState(() => MyApp.network = NetworkStatus.connect);
            bool data = PreferenceUtils.getBool('stateInternet') ?? false;
            print('value stateInternet $data');
            if (data) {
              _showAlertNetwork();
            } else {
              PreferenceUtils.setBool('stateInternet', true);
              bool data = PreferenceUtils.getBool('stateInternet') ?? false;
              print('value stateInternet after update $data');
            }
            break;
          case InternetConnectionStatus.disconnected:
            print('không có internet');
            setState(() => {MyApp.network = NetworkStatus.disconnect, _showAlertNetwork()});
            break;
        }
      },
    );
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: waitForMs), function);
  }

  _showAlertNetwork() async {
    print('có internet main');
    String hasConnect = "has internet";
    String noConnect = "no internet";
    ScaffoldMessenger.of(locator<NavigationService>().navigatorKey.currentContext!).showSnackBar(
      SnackBar(
        // behavior: SnackBarBehavior.floating,
        backgroundColor: NetworkStatus.connect == MyApp.network ? kThemeApp : kredAccent,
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
          BlocProvider<TicketsCubit>(
              create: (context) => TicketsCubit(ticketRepo, socketChat),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ShowHideBottomCubit>(
              create: (context) => ShowHideBottomCubit(),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<TicketDetailCubit>(
              create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ChatCubit>(
              create: (context) => ChatCubit(SocketChat()), child: ChatsScreen()),
          BlocProvider<ChatPageCubit>(
              create: (context) => ChatPageCubit(SocketChat(), ChatRepository(), ticketRepo)),
          BlocProvider<ContactsCubit>(
              create: (context) => ContactsCubit(customersRepo), child: ContactScreen()),
          BlocProvider<SettingCubit>(
              create: (context) => SettingCubit(SettingRepo()), child: ContactScreen()),
          // BlocProvider<NotificationCubit>(create: (context) => NotificationCubit(notifiRepo, socketChat)),
          BlocProvider<NotificationCubit>(
              create: (context) => NotificationCubit(notifiRepo, socketChat), child: HomeScreen()),
          BlocProvider<TicketNewCubit>(
              create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat),
              child: ScreenNewTicket(newContact: const Contact.empty())),
          BlocProvider<ChatCubit>(
              create: (context) => ChatCubit(SocketChat()), child: TicketScreen()),
          BlocProvider<CloseChatCubit>(
              create: (context) => CloseChatCubit(TicketRepository(), socketChat),
              child: ScreenCloseChat()),
          BlocProvider<ContactNewCubit>(
              create: (context) => ContactNewCubit(customersRepo), child: const ScreenNewContact()),
          BlocProvider<ChartCubit>(create: (context) => ChartCubit(SettingRepo())),
          BlocProvider<TicketNewCubit>(
              create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat),
              child: const HomeScreen()),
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
                bodyLarge: TextStyle(color: Colors.black),
              ),
              appBarTheme: const AppBarTheme(
                color: kThemeApp, // Màu chủ đề cho AppBar
              ),
              fontFamily: 'Rubik',
              primarySwatch: Colors.blueGrey,
            ),
            // theme: ThemeData(),
            // darkTheme: ThemeData.dark(), MODE follow system device
            themeMode: ThemeMode.system,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: _locale,
            home: BlocBuilder<AuthenticationBloc, AuthenticationState>(builder: (context, state) {
              switch (state.page) {
                case AuthenticationPage.intro:
                  return IntroPage(
                    userRepository: userRepository,
                  );
                case AuthenticationPage.login:
                  return LoginScreen(
                    userRepository: userRepository,
                  );
                case AuthenticationPage.main:
                  return const HomeScreen();
              }
            }),
          ),
        ));
  }
}

final userRepository = UserRepository();
void showMyDialog({String message = ''}) {
  if (locator<NavigationService>().navigatorKey.currentContext != null) {
    showDialog(
        context: locator<NavigationService>().navigatorKey.currentContext!,
        barrierColor: Colors.transparent,
        barrierDismissible: true,
        builder: (context) {
          Future.delayed(const Duration(seconds: 3), () {
            BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationLoggedOut());
            PreferenceUtils.remove("profile");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => LoginScreen(userRepository: userRepository),
              ),
              ModalRoute.withName(RoutePaths.screen_signIn),
            );
          });
          return const AlertDialog(
            title: Text('Expired Token'),
            content: Text('Please log in again'),
          );
        });
  }
}

// void routerCallScreen({required MiFoneHelper helper, required Call currentCall}) {
//   if (locator<NavigationService>().navigatorKey.currentContext != null) {
//     Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
//         MaterialPageRoute(builder: (context) => CallScreenWidget(helper, currentCall, "INCOMING")));
//   }
// }
