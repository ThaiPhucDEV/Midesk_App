import 'dart:developer';

import 'package:midesk/screen/home_screen/bottomNav/setting/screen/Setting_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'bloc/chat_bloc/page/chat_page_cubit.dart';
import 'bloc/close_chat/close_chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'lang/l10n/language_constant.dart';
import 'libs/dart_sip/src/mifone_helper.dart';
import 'model/home/contacts/contact.dart';
import 'model/user/user_locator.dart';
import 'network/api_provider/ticket_api.dart';
import 'screen/chat/chat_screen.dart';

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
      child: MultiBlocProvider(providers: [
        BlocProvider<TicketsCubit>(create: (context) => TicketsCubit(TicketRepository(), SocketChat()), child: MyApp()),
        BlocProvider<AuthenticationBloc>(create: (context) {
          // return AuthenticationBloc(
          // userRepository: context.read<UserRepository>());
          return AuthenticationBloc(userRepository: context.read<UserRepository>())..add(AuthenticationInited());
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
    PreferenceUtils.setBool('stateInternet', false);
    listenConnect();
    WidgetsBinding.instance.addObserver(this);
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
            NetworkStatus.connect == MyApp.network ? const Icon(Icons.wifi) : const Icon(Icons.wifi_off),
            const SizedBox(width: 8.0),
            SizedBox(
              width: 300,
              child: Text(
                NetworkStatus.connect == MyApp.network ? FunctionCommon.getAlert(hasConnect) : FunctionCommon.getAlert(noConnect),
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
              create: (context) => TicketsCubit(ticketRepo, socketChat), child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ShowHideBottomCubit>(create: (context) => ShowHideBottomCubit(), child: TicketScreen(scrollController: scrollController)),
          BlocProvider<TicketDetailCubit>(
              create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat), child: TicketScreen(scrollController: scrollController)),
          BlocProvider<ChatCubit>(create: (context) => ChatCubit(SocketChat()), child: ChatsScreen()),
          BlocProvider<ChatPageCubit>(create: (context) => ChatPageCubit(SocketChat(), ChatRepository(), ticketRepo)),
          BlocProvider<ContactsCubit>(create: (context) => ContactsCubit(customersRepo), child: ContactScreen()),
          BlocProvider<SettingCubit>(create: (context) => SettingCubit(SettingRepo()), child: ContactScreen()),
          // BlocProvider<NotificationCubit>(create: (context) => NotificationCubit(notifiRepo, socketChat)),
          BlocProvider<NotificationCubit>(create: (context) => NotificationCubit(notifiRepo, socketChat)),
          BlocProvider<TicketNewCubit>(
              create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat),
              child: ScreenNewTicket(newContact: const Contact.empty())),
          BlocProvider<ChatCubit>(create: (context) => ChatCubit(SocketChat()), child: TicketScreen()),
          BlocProvider<CloseChatCubit>(create: (context) => CloseChatCubit(TicketRepository(), socketChat), child: ScreenCloseChat()),
          BlocProvider<ContactNewCubit>(create: (context) => ContactNewCubit(customersRepo), child: const ScreenNewContact()),
          BlocProvider<ChartCubit>(create: (context) => ChartCubit(SettingRepo())),
          BlocProvider<TicketNewCubit>(create: (context) => TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat), child: const HomeScreen()),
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
              })),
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

void routerCallScreen({required MiFoneHelper helper, required Call currentCall}) {
  if (locator<NavigationService>().navigatorKey.currentContext != null) {
    Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
        MaterialPageRoute(builder: (context) => CallScreenWidget(helper, currentCall, "INCOMING")));
  }
}
