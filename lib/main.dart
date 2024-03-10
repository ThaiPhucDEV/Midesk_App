import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_cubit.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_cubit.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_cubit.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/setting_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/screen_close_chat.dart';
import 'package:midesk/screen/home_screen/bottomNav/contact/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_new_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/network_service/network_service.dart';
import 'package:midesk/service/service_firebase.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/service/socket/socket_service_viewticket.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/close_chat/close_chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'lang/l10n/language_constant.dart';
import 'libs/dart_sip/src/mifone_helper.dart';
import 'model/home/contacts/contact.dart';
import 'model/home/contacts/contacts.dart';
import 'network/api_provider/ticket_api.dart';
import 'network/app_exception.dart';
import 'screen/chat/chat_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// 1 check backgroundless
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message: $message");
}

String locateCurrent = '';
Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  // await SingletonService().
  await SingletonService().setupLocator();
  await PreferenceUtils.init();
  await dotenv.load(fileName: ".env");
  Bloc.observer = MyBlocObserver();
  await Firebase.initializeApp();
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
      child: MultiBlocProvider(
        providers: [
          BlocProvider<TicketsCubit>(create: (context) => TicketsCubit(TicketRepository(), SocketChat()), child: MyApp()),
        ],
        child: BlocProvider<AuthenticationBloc>(
            create: (context) {
              return AuthenticationBloc(userRepository: context.read<UserRepository>())..add(AuthenticationInited());
            },
            child: MyApp()),
      )));
}

List<String> extractNumbers(String input) {
  RegExp regex = RegExp(r'\b\d+\b');
  Iterable<RegExpMatch> matches = regex.allMatches(input);

  List<String> numbers = [];
  for (RegExpMatch match in matches) {
    numbers.add(match.group(0)!);
  }
  return numbers;
}

final userRepository = UserRepository();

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

class _MyAppState extends State<MyApp> {
  // DioHttpProvider api = DioHttpProvider();
  final _firebase = ServiceFireBase();
  final userRepository = UserRepository();
  final ticketRepo = TicketRepository();
  final customersRepo = ContactsRepo();
  final seemoreRepo = SeemoreRepository();
  final notifiRepo = NotificationRepo();
  final socketChat = SocketChat();
  // late TicketsCubit cubitTickets;

  TicketAPI api = TicketAPI();
  late Locale _locale;
  ScrollController scrollController = ScrollController();
  final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  setLocale(Locale locale) {
    setState(() {
      _locale = locale;
      locateCurrent = locale.languageCode;
    });
  }

  @override
  void didChangeDependencies() {
    getLocale().then((locale) => {setLocale(locale)});
    super.didChangeDependencies();
  }

  ConnectivityResult _connectionStatus = ConnectivityResult.none;
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  @override
  void initState() {
    _firebase.init();
    initConnectivity();
    super.initState();
    listenConnect();
    initInternet();
    // cubitTickets = BlocProvider.of<TicketsCubit>(context);
    // _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    // _connectivitySubscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult event) {
    //   if (event == ConnectivityResult.wifi || event == ConnectivityResult.mobile) {
    //     _showInternet(true);
    //   } else {
    //     _showInternet(false);
    //   }
    // });
    // handleInternet();
  }

  initInternet() {
    PreferenceUtils.setBool('stateInternet', false);
  }

  void listenConnect() async {
    InternetConnectionChecker().onStatusChange.listen(
      (InternetConnectionStatus status) {
        switch (status) {
          case InternetConnectionStatus.connected:
            print('có internet');
            PreferenceUtils.setBool('stateInternet', true);
            setState(() => {MyApp.network = NetworkStatus.connect, _showAlertNetwork()});
            break;
          case InternetConnectionStatus.disconnected:
            print('không có internet');
            PreferenceUtils.setBool('stateInternet', true);
            setState(() => {MyApp.network = NetworkStatus.disconnect, _showAlertNetwork()});
            break;
        }
      },
    );
  }

  Timer? timer;
  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    setState(() {
      if (result == ConnectivityResult.mobile || result == ConnectivityResult.wifi) {
        MyApp.checkConnect = 'Đã có kết nối mạng';
        print('has internet');
      } else {
        MyApp.checkConnect = "Bạn bị mất kết nối mạng";
        print('NO internet');
      }
    });
  }

  void debouncing({required Function() function, int waitForMs = 1000}) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: waitForMs), function);
  }

  _showAlertNetwork() async {
    bool isCheckConnect = PreferenceUtils.getBool('stateInternet') ?? false;
    if (isCheckConnect) {
      String hasConnect = "has internet";
      String noConnec = "no internet";
      ScaffoldMessenger.of(locator<NavigationService>().navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          backgroundColor: NetworkStatus.connect == MyApp.network ? kThemeApp : kredAccent,
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NetworkStatus.connect == MyApp.network ? const Icon(Icons.wifi) : const Icon(Icons.wifi_off),
              const SizedBox(width: 8.0),
              Text(NetworkStatus.connect == MyApp.network
                  ? FunctionCommon.getAlert(hasConnect)
                  : FunctionCommon.getAlert(noConnec)),
            ],
          ),
        ),
      );
      await PreferenceUtils.setBool('stateInternet', false);
      print('statee $isCheckConnect');
    }

    // showDialog(
    //   context: locator<NavigationService>().navigatorKey.currentContext!,
    //   builder: (context) => AlertDialog(
    //     title: Text("Không có kết nối mạng"),
    //     content: Text("Vui lòng kiểm tra kết nối mạng của bạn."),
    //     actions: [
    //       TextButton(
    //         onPressed: () => Navigator.pop(context),
    //         child: Text("OK"),
    //       ),
    //     ],
    //   ),
    // );
  }

  Future<void> initConnectivity() async {
    late ConnectivityResult result;
    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      log('Couldn\'t check connectivity status', error: e);
      return;
    }
    if (!mounted) {
      return Future.value(null);
    }
    return _updateConnectionStatus(result);
  }

  Future<bool> checkConnection() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.mobile) {
      return true;
      // I am connected to a mobile network.
    } else if (connectivityResult == ConnectivityResult.wifi) {
      return true;
    } else {
      return false;
    }
    // I am connected to a wifi network.
    // } else if (connectivityResult == ConnectivityResult.ethernet) {
    //   // I am connected to a ethernet network.
    // } else if (connectivityResult == ConnectivityResult.vpn) {
    //   // I am connected to a vpn network.
    //   // Note for iOS and macOS:
    //   // There is no separate network interface type for [vpn].
    //   // It returns [other] on any device (also simulator)
    // } else if (connectivityResult == ConnectivityResult.bluetooth) {
    //   // I am connected to a bluetooth.
    // } else if (connectivityResult == ConnectivityResult.other) {
    //   // I am connected to a network which is not in the above mentioned networks.
    // } else if (connectivityResult == ConnectivityResult.none) {
    //   // I am not connected to any network.
    // }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider<TicketsCubit>(
              create: (context) => TicketsCubit(ticketRepo, socketChat), child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ShowhidebottomCubit>(
              create: (context) => ShowhidebottomCubit(), child: TicketScreen(scrollController: scrollController)),
          BlocProvider<TicketDetailCubit>(
              create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat),
              child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ChatCubit>(create: (context) => ChatCubit(SocketChat()), child: ChatsScreen()),
          BlocProvider<ContactsCubit>(create: (context) => ContactsCubit(customersRepo), child: ContactScreen()),
          BlocProvider<SettingCubit>(create: (context) => SettingCubit(SettingRepo()), child: ContactScreen()),
          BlocProvider<NotificationCubit>(create: (context) => NotificationCubit(notifiRepo, socketChat)),
          BlocProvider<TicketNewCubit>(
            create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat),
            child: ScreenNewTicket(newContact: const Contact.empty()),
          ),
          BlocProvider<TicketNewCubit>(
              create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat), child: const HomeScreen()),
          BlocProvider<ChatCubit>(create: (context) => ChatCubit(SocketChat()), child: TicketScreen()),
          BlocProvider<CloseChatCubit>(create: (context) => CloseChatCubit(TicketRepository()), child: ScreenCloseChat()),
          BlocProvider<ContactNewCubit>(create: (context) => ContactNewCubit(customersRepo), child: const ScreenNewContact()),
          BlocProvider<NotificationCubit>(
              create: (context) => NotificationCubit(notifiRepo, socketChat), child: const HomeScreen())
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
              })),
        ));
  }
}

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

void routerCallScreen({required MiFoneHelper helper, required Call currentCall}) {
  if (locator<NavigationService>().navigatorKey.currentContext != null) {
    Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
        MaterialPageRoute(builder: (context) => CallScreenWidget(helper, currentCall, "INCOMING")));
  }
}
