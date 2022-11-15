import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/libs/src/sip_ua_helper.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc/ticket_bloc.dart';
import 'network/rest_api.dart';
import 'screen/chat/chat_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future multipleRegistrationFirbase() async {
  await FirebaseMessaging.instance.getInitialMessage();
}

Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  NavigationService().setupLocator();
  await dotenv.load(fileName: ".env");
  Bloc.observer = MyBlocObserver();

  await Firebase.initializeApp();
  multipleRegistrationFirbase();
  // FirebaseMessaging messaging = FirebaseMessaging.instance;

  // NotificationSettings settings = await messaging.requestPermission(
  //   alert: true,
  //   announcement: false,
  //   badge: true,
  //   carPlay: false,
  //   criticalAlert: false,
  //   provisional: false,
  //   sound: true,
  // );

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message whilst in the foreground!');
    print('Message notifi: ${message.notification}');
    print('Message data: ${message.data}' + '${message.notification?.title}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');
    }
  });

  // Future<void> _firebaseMessagingBackgroundHandler(
  //     RemoteMessage message) async {
  //   // If you're going to use other Firebase services in the background, such as Firestore,
  //   // make sure you call `initializeApp` before using other Firebase services.
  //   await Firebase.initializeApp();
  //   print("Handling a background message: ${message.messageId}");
  // }

  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // print('User granted permission: ${settings.authorizationStatus}');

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

class MyApp extends StatefulWidget {
  MyApp({
    Key? key,
  }) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  DioHttpProvider api = DioHttpProvider();

  // This widget is the root of your application.
  @override
  void initState() {
    super.initState();
    FirebaseMessaging _firebaseMessaging =
        FirebaseMessaging.instance; // Change here
    _firebaseMessaging.getToken().then((token) {
      print("token is $token");
    });
  }

  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepository();
    final ticketRepo = TicketRepository();
    final customersRepo = ContactsRepo();
    final notifiRepo = NotificationRepo();
    final SIPUAHelper _helper = SIPUAHelper();
    PreferenceUtils.init();
    return MultiBlocProvider(
      providers: [
        BlocProvider<TicketBloc>(
          create: (context) => TicketBloc(),
          lazy: false,
        ),
        BlocProvider<TicketsCubit>(
            create: (context) => TicketsCubit(ticketRepo),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<TicketDetailCubit>(
            create: (context) =>
                TicketDetailCubit(context.read<TicketRepository>()),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(), child: ChatsScreen(_helper)),
        BlocProvider<ContactsCubit>(
          create: (context) => ContactsCubit(customersRepo),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(notifiRepo),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('mn', 'MN'),
        navigatorKey: locator<NavigationService>().navigatorKey,
        //onGenerateRoute: generateRoute,
        theme: ThemeData(
          fontFamily: 'Rubik',
          primarySwatch: Colors.blueGrey,
        ),
        home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
          builder: (context, state) {
            if (state is AuthenticationAuthenticated) {
              return const HomeScreen();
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
            if (state is AuthenticationUnauthenticated)
              //  if (userRepository.isLogin == true) {

              // return LoginScreen( );

              return IntroPage(userRepository: userRepository);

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
}
