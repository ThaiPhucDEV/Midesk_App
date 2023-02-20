import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/libs/src/sip_ua_helper.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/local_notification_service.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/store/share_preference_manager.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc/ticket_bloc.dart';
import 'bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'network/rest_api.dart';
import 'screen/chat/chat_screen.dart';
import 'package:firebase_core/firebase_core.dart';

// 1 check backgroundless
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message: ${message}");
}

//declare messaging 1
FirebaseMessaging messaging = FirebaseMessaging.instance;

//declare local notiservice 2
var _localNotiService = LocalNotificationService();

Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  NavigationService().setupLocator();
  await dotenv.load(fileName: ".env");
  Bloc.observer = MyBlocObserver();
  await Firebase.initializeApp();

  //Khoi tao _localNotiService 3
  await _localNotiService.intialize();

//Get device token 4
  var token = await FirebaseMessaging.instance.getToken();
  if (token != null) {
    print('this is tokent device');
    print(token.toString());
  }

//Hien thi noti khi chua chay app 5
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//Lay message khi mo app 6//kill
  var initital = await messaging.getInitialMessage();

  if (initital != null) {
    print(initital.toMap());
    var route = initital.data['screen'];
    print('GOT A ROUTE');
    print(route);
    if (route != null) {
      locator<NavigationService>().navigatorKey.currentState?.pushNamed(route);
    }
  }

//Hien thi va action khi dang mo app khac
  FirebaseMessaging.onMessageOpenedApp.listen((remote) {
    var route = remote.data['screen'];
    print('GOT A ROUTE');
    print(route);
    if (route != null)
      locator<NavigationService>().navigatorKey.currentState?.pushNamed(route);
  });

//Hien noti khi app dang chay
  FirebaseMessaging.onMessage.listen((event) {
    var noti = event.notification!;
    _localNotiService.showNotificationWithPayload(
        id: 123 ?? 1,
        title: noti.title ?? '',
        body: noti.body ?? '',
        payload: event.data['screen'] ?? '');
  });

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) {
            return UserRepository();
          },
        ),
        RepositoryProvider(
          create: (context) => TicketRepository(),
        ),
        RepositoryProvider(
          create: (context) => NotificationRepo(),
        )
      ],
      child: BlocProvider<AuthenticationBloc>(
          create: (context) {
            return AuthenticationBloc(
                userRepository: context.read<UserRepository>())
              ..add(AppStarted());
          },
          child: MyApp()),
    ),
  );
}

final userRepository = UserRepository();

class MyApp extends StatefulWidget {
  MyApp({
    Key? key,
  }) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  DioHttpProvider api = DioHttpProvider();

  @override
  void initState() {
    init();
    super.initState();
  }

  init() async {
    // await LocalNotificationService().intialize();
    // listenToNotification();

    ///gives you the message on which user taps
    ///and it opened the app from terminated state
    // FirebaseMessaging.instance.getInitialMessage().then((message) {
    //   if (message != null) {
    //     print("[FCM] getInitialMessage  ${message}");
    //     // final routeFromMessage = message.data["route"];

    //     // Navigator.of(context).pushNamed(routeFromMessage);
    //   }
    // });

    // foreground
    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   print('Got a message whilst in the foreground!');
    //   //print('Message data: ${message.notification!.title}');
    //   LocalNotificationService().showNotification(
    //       id: message.notification.hashCode,
    //       title: message.notification!.title!,
    //       body: message.notification!.body!);
    //   if (message.notification != null) {
    //     print('Message also contained a notification: ${message.notification}');
    //   }
    // });

    ///When the app is in background but opened and user taps
    ///on the notification
    // FirebaseMessaging.onMessageOpenedApp.listen((message) {
    //   print('Background Tapped Notification  ${message}');
    //   // final routeFromMessage = message.data["route"];

    //   // Navigator.of(context).pushNamed(routeFromMessage);
    // });
  }

  @override
  Widget build(BuildContext context) {
    // bool isLogin = locator<SharedPreferencesManager>().onboard;
    final userRepository = UserRepository();
    final ticketRepo = TicketRepository();
    final customersRepo = ContactsRepo();
    final seemoreRepo = SeemoreRepository();
    final notifiRepo = NotificationRepo();
    final SIPUAHelper _helper = SIPUAHelper();
    PreferenceUtils.init();
    return MultiBlocProvider(
      providers: [
        BlocProvider<TicketBloc>(
          create: (context) => TicketBloc(),
          lazy: false,
        ),
        BlocProvider<TicketSeemoreCubit>(
          create: (context) => TicketSeemoreCubit(
              ticketRepo: ticketRepo, seemoreRepo: seemoreRepo),
          lazy: false,
        ),
        BlocProvider<TicketsCubit>(
            create: (context) => TicketsCubit(ticketRepo),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<TicketDetailCubit>(
            create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(), child: const ChatsScreen()),
        BlocProvider<ContactsCubit>(
          create: (context) => ContactsCubit(customersRepo),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(notifiRepo),
        ),
        BlocProvider<TicketNewCubit>(
          create: (context) => TicketNewCubit(ticketRepo: ticketRepo),
          child: ScreenNewTicket(),
          lazy: false,
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: AppRoute().generateRoute,
        debugShowCheckedModeBanner: false,
        locale: const Locale('mn', 'MN'),
        navigatorKey: locator<NavigationService>().navigatorKey,
        // onGenerateRoute: generateRoute,
        theme: ThemeData(
          fontFamily: 'Rubik',
          primarySwatch: Colors.blueGrey,
        ),
        home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
          builder: (context, state) {
            if (state is AuthenticationAuthenticated) {
              return HomeScreen();
            }
            if (state is AuthenticationLoading) {
              return Scaffold(
                body: Container(
                  color: Colors.white,
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const <Widget>[
                      SizedBox(
                        height: 25.0,
                        width: 25.0,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF6584f7)),
                          strokeWidth: 4.0,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }
            if (state is AuthenticationUnauthenticated) {
              return LoginScreen(
                userRepository: UserRepository(),
              );
            }

            return Scaffold(
              body: Container(
                color: Colors.white,
                width: MediaQuery.of(context).size.width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const <Widget>[
                    SizedBox(
                      height: 25.0,
                      width: 25.0,
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF6584f7)),
                        strokeWidth: 4.0,
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // void listenToNotification() => LocalNotificationService()
  //     .onNotificationClick
  //     .stream
  //     .listen(onNoticationListener);

  // void onNoticationListener(String? payload) {
  //   if (payload != null && payload.isNotEmpty) {
  //     print('payload $payload');
  //   }
  // }
}

void showMyDialog({String message = ''}) {
  if (locator<NavigationService>().navigatorKey.currentContext != null) {
    showDialog(
        context: locator<NavigationService>().navigatorKey.currentContext!,
        barrierColor: Colors.transparent,
        barrierDismissible: true,
        builder: (context) {
          Future.delayed(const Duration(seconds: 3), () {
            BlocProvider.of<AuthenticationBloc>(context).add(LoggedOut());
            PreferenceUtils.remove("profile");
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    LoginScreen(userRepository: userRepository),
              ),
              ModalRoute.withName(RoutePaths.screen_signIn),
            );
          });
          return AlertDialog(
            title: const Text('Failed'),
            content: Text(message),
          );
        });
  }
}
