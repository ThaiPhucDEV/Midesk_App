import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar/isar.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/contact_bloc/contact_new/contact_new_cubit.dart';
import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/nofitication_repository.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/screen_close_chat.dart';
import 'package:midesk/screen/home_screen/bottomNav/Contact_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_new_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_tickets_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/service_firebase.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/service/socket/socket_service_viewticket.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/close_chat/close_chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'model/home/contacts/contact.dart';
import 'model/home/ticket/ticket/tags.dart';
import 'model/home/ticket/ticket/tickets.dart';
import 'network/rest_api.dart';
import 'screen/chat/chat_screen.dart';
import 'package:firebase_core/firebase_core.dart';

// 1 check backgroundless
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message: ${message}");
}

Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  NavigationService().setupLocator();
  await dotenv.load(fileName: ".env");
  Bloc.observer = MyBlocObserver();
  await Firebase.initializeApp();
  await IsarService().openDB();
  //handle event when in open,in use
  //FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  //handle event when have listen
  FirebaseMessaging.onMessage.listen(_firebaseMessagingBackgroundHandler);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => UserRepository()),
        RepositoryProvider(create: (context) => TicketRepository()),
        RepositoryProvider(create: (context) => NotificationRepo()),
        RepositoryProvider(create: (context) => SeemoreRepository()),
        RepositoryProvider(create: (context) => ChatRepository()),
      ],
      child: BlocProvider<AuthenticationBloc>(
          create: (context) {
            return AuthenticationBloc(
                userRepository: context.read<UserRepository>())
              ..add(AuthenticationInited());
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
  final _firebase = ServiceFireBase();
  @override
  void initState() {
    _firebase.init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepository();
    final ticketRepo = TicketRepository();
    final customersRepo = ContactsRepo();
    final seemoreRepo = SeemoreRepository();
    final notifiRepo = NotificationRepo();
    final socket = SocketChat();
    PreferenceUtils.init();

    return MultiBlocProvider(
      providers: [
        BlocProvider<TicketsCubit>(
            create: (context) => TicketsCubit(ticketRepo, socket),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<TicketDetailCubit>(
            create: (context) => TicketDetailCubit(
                ticketRepo, seemoreRepo, SocketTicket(), socket),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(socket),
            child: ChatsScreen(SIPUAHelper())),
        BlocProvider<ContactsCubit>(
          create: (context) => ContactsCubit(customersRepo),
          child: ContactScreen(),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(notifiRepo, socket),
        ),
        BlocProvider<TicketNewCubit>(
          create: (context) => TicketNewCubit(
            ticketRepo: ticketRepo,
          ),
          child: ScreenNewTicket(newContact: const Contact.empty()),
        ),
        BlocProvider<CloseChatCubit>(
          create: (context) => CloseChatCubit(TicketRepository()),
          child: const ScreenCloseChat(),
        ),
        BlocProvider<ContactNewCubit>(
          create: (context) => ContactNewCubit(customersRepo),
          child: const ScreenNewContact(),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(notifiRepo, socket),
          child: HomeScreen(SIPUAHelper()),
        )
      ],
      child: MaterialApp(
        onGenerateRoute: AppRoute().generateRoute,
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
                return HomeScreen(SIPUAHelper());
            }
          },
        ),
      ),
    );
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
            BlocProvider.of<AuthenticationBloc>(context)
                .add(AuthenticationLoggedOut());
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



// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
// import 'package:midesk/bloc/auth_bloc/auth_event.dart';
// import 'package:midesk/bloc/auth_bloc/auth_state.dart';
// import 'package:midesk/bloc/notification_cubit/notification_cubit.dart';
// import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
// import 'package:midesk/bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
// import 'package:midesk/core/observe.dart';
// import 'package:midesk/libs/sip_ua.dart';
// import 'package:midesk/respository/contacts_repository.dart';
// import 'package:midesk/respository/nofitication_repository.dart';
// import 'package:midesk/respository/seemore_repository.dart';
// import 'package:midesk/respository/ticket_repository.dart';
// import 'package:midesk/respository/user_repository.dart';
// import 'package:midesk/screen/assistant/login_screen.dart';
// import 'package:midesk/screen/home_screen/bottomNav/Contact_screen.dart';
// import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
// import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
// import 'package:midesk/screen/home_screen/home_screen.dart';
// import 'package:midesk/screen/navigation/router.dart';
// import 'package:midesk/screen/splash_screen/intro_page.dart';
// import 'package:midesk/service/service_firebase.dart';
// import 'package:midesk/service/service_location.dart';
// import 'package:midesk/service/socket/socket_service.dart';
// import 'package:midesk/utils/preference_utils.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'bloc/chat_bloc/chat_cubit.dart';
// import 'bloc/contact_bloc/cubit/contact_cubit.dart';
// import 'bloc/ticket_bloc/ticket_bloc.dart';
// import 'bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
// import 'bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
// import 'model/home/contacts/contact.dart';
// import 'network/rest_api.dart';
// import 'screen/chat/chat_screen.dart';
// import 'package:firebase_core/firebase_core.dart';

// // 1 check backgroundless
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   print("Handling a background message: ${message}");
// }

// Future main() async {
//   debugPaintSizeEnabled = false;
//   WidgetsFlutterBinding.ensureInitialized();
//   NavigationService().setupLocator();
//   await dotenv.load(fileName: ".env");
//   Bloc.observer = MyBlocObserver();
//   await Firebase.initializeApp();

//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//   runApp(
//     MultiRepositoryProvider(
//       providers: [
//         RepositoryProvider(
//           create: (context) {
//             return UserRepository();
//           },
//         ),
//         RepositoryProvider(
//           create: (context) => TicketRepository(),
//         ),
//         RepositoryProvider(
//           create: (context) => NotificationRepo(),
//         )
//       ],
//       child: BlocProvider<AuthenticationBloc>(
//           create: (context) {
//             return AuthenticationBloc(
//                 userRepository: context.read<UserRepository>())
//               ..add(AuthenticationInited());
//           },
//           child: MyApp()),
//     ),
//   );
// }

// final userRepository = UserRepository();

// class MyApp extends StatefulWidget {
//   MyApp({
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   DioHttpProvider api = DioHttpProvider();
//   final _firebase = ServiceFireBase();
//   final SIPUAHelper _helper = SIPUAHelper();
//   @override
//   void initState() {
//     _firebase.init();
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userRepository = UserRepository();
//     final ticketRepo = TicketRepository();
//     final customersRepo = ContactsRepo();
//     final seemoreRepo = SeemoreRepository();
//     final notifiRepo = NotificationRepo();
//     final socket = SocketService();
//     PreferenceUtils.init();
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<TicketBloc>(
//           create: (context) => TicketBloc(),
//         ),
//         BlocProvider<TicketSeemoreCubit>(
//           create: (context) => TicketSeemoreCubit(
//               ticketRepo: ticketRepo, seemoreRepo: seemoreRepo),
//         ),
//         BlocProvider<TicketsCubit>(
//             create: (context) => TicketsCubit(ticketRepo, socket),
//             // lazy: false,
//             child: TicketScreen()),
//         BlocProvider<TicketDetailCubit>(
//             create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo),
//             // lazy: false,
//             child: TicketScreen()),
//         BlocProvider<ChatCubit>(
//             create: (context) => ChatCubit(SocketService()),
//             child: ChatsScreen(_helper)),
//         BlocProvider<ContactsCubit>(
//           create: (context) => ContactsCubit(customersRepo),
//           child: ContactScreen(_helper),
//         ),
//         BlocProvider<NotificationCubit>(
//           create: (context) => NotificationCubit(notifiRepo),
//         ),
//         BlocProvider<TicketNewCubit>(
//           create: (context) => TicketNewCubit(ticketRepo: ticketRepo),
//           child: ScreenNewTicket(newContact: const Contact.empty()),
//         ),
//       ],
//       child: MaterialApp(
//         onGenerateRoute: AppRoute().generateRoute,
//         debugShowCheckedModeBanner: false,
//         locale: const Locale('mn', 'MN'),
//         navigatorKey: locator<NavigationService>().navigatorKey,
//         //onGenerateRoute: generateRoute,
//         theme: ThemeData(
//           fontFamily: 'Rubik',
//           primarySwatch: Colors.blueGrey,
//         ),
//         home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
//           builder: (context, state) {
//             switch (state.page) {
//               case AuthenticationPage.intro:
//                 return IntroPage(
//                   userRepository: userRepository,
//                 );
//               case AuthenticationPage.login:
//                 return LoginScreen(
//                   userRepository: userRepository,
//                 );
//               case AuthenticationPage.main:
//                 return HomeScreen(_helper);
//             }
//           },
//         ),
//       ),
//     );
//   }
// }

// void showMyDialog({String message = ''}) {
//   if (locator<NavigationService>().navigatorKey.currentContext != null) {
//     showDialog(
//         context: locator<NavigationService>().navigatorKey.currentContext!,
//         barrierColor: Colors.transparent,
//         barrierDismissible: true,
//         builder: (context) {
//           Future.delayed(const Duration(seconds: 3), () {
//             BlocProvider.of<AuthenticationBloc>(context)
//                 .add(AuthenticationLoggedOut());
//             PreferenceUtils.remove("profile");
//             Navigator.pushAndRemoveUntil(
//               context,
//               MaterialPageRoute(
//                 builder: (context) =>
//                     LoginScreen(userRepository: userRepository),
//               ),
//               ModalRoute.withName(RoutePaths.screen_signIn),
//             );
//           });
//           return AlertDialog(
//             title: const Text('Failed'),
//             content: Text(message),
//           );
//         });
//   }
// }
