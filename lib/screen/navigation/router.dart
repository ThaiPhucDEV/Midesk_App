import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/repositories/contacts_repository.dart';
import 'package:midesk/repositories/seemore_repository.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import 'package:midesk/repositories/user_repository.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/login/login_screen.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_information.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_new_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_Webview.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../bloc/chat_bloc/page/chat_page_cubit.dart';
import '../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../repositories/chat_respository.dart';
import '../home_screen/bottomNav/customer/screen_profile.dart';
import '../home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import 'Argument/agrument.dart';

class AppRoute {
  final ticketRepo = TicketRepository();
  final userRepo = UserRepository();
  final seemoreRepo = SeemoreRepository();
  final contactRepo = ContactsRepo();
  final socketChat = SocketChat();
  final chatRepository = ChatRepository();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Route<dynamic>? generateRoute(RouteSettings settings) {
    var cubit = TicketNewCubit(ticketRepo: ticketRepo, socket: socketChat);

    switch (settings.name) {
      case RoutePaths.screen_chatDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgChatDetail arg = settings.arguments as ArgChatDetail;
            print('isFrom ${arg.isFromFCM}');
            return BlocProvider(
              create: (context) => ChatPageCubit(socketChat, chatRepository, ticketRepo),
              child: ChatPage(
                  flag: arg.flag,
                  isFromFCM: arg.isFromFCM,
                  newChats: arg.newChats,
                  idChat: arg.idChat,
                  typeChat: arg.typeChat,
                  avatar: arg.chats.avatar,
                  countNewChat: arg.countNewChat,
                  chats: arg.chats,
                  idKey: arg.chats.id_key.toString()),
            );
          },
        );
      case RoutePaths.screen_ticketDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgDetailTicket arg = settings.arguments as ArgDetailTicket;
            return BlocProvider(
              create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat),
              child: DetailTicketScreen(
                id: arg.id, currentScreen: arg.screen,
                //  indexx: arg.index,
              ),
            );
          },
        );

      case RoutePaths.screen_ticketSeemore:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgSeemore seemoreArgument = settings.arguments as ArgSeemore;
            return SeemoreScreen(
              id: seemoreArgument.id,
              checkPer: seemoreArgument.checkPer,
            );
          },
        );

      case RoutePaths.screen_inforContact:
        ArgInforContact agrument = settings.arguments as ArgInforContact;
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            return BlocProvider(
              create: (context) => ContactsCubit(contactRepo),
              // value: BlocProvider.of<ContactsCubit>(context),
              child: ScreenInformation(
                tContact: agrument.tContact,
                id: agrument.id,
                idKey: agrument.idKey,
                contactType: agrument.contactType,
                type: agrument.type ?? TypeScreen.fromTicket,
              ),
            );
          },
        );
      case RoutePaths.screen_webView:
        ArgWebView agrument = settings.arguments as ArgWebView;
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            return ScreenWebView(title: agrument.title, url: agrument.url);
          },
        );

      // case RoutePaths.screen_call_activity:
      //   return CupertinoPageRoute(
      //     settings: settings,
      //     builder: (context) {
      //       return CallScreenWidget("remoteCall");
      //     },
      //   );
      case RoutePaths.screen_signIn:
        // ArgWebView agrument = settings.arguments as ArgWebView;
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            return LoginScreen(
              userRepository: userRepo,
            );
          },
        );
      case RoutePaths.screen_createTicket:
        ArgNewTicket argNewTicket = settings.arguments as ArgNewTicket;
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (context) {
            return MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
              ],
              child: ScreenNewTicket(newContact: argNewTicket.newContact, newScreen: argNewTicket.newScreen),
            );
          },
        );
      case RoutePaths.screen_callingPage:
        ArgCallingPage arg = settings.arguments as ArgCallingPage;
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (context) {
            return MultiBlocProvider(
              providers: [BlocProvider.value(value: cubit)],
              child: CallingPage(
                isCallOut: arg.isCallOut,
                displayName: arg.displayName,
                extension: arg.extension,
                currCall: arg.currCall,
                isFromPusher: arg.isFromPusher,
                isLaunchedApp: arg.isLaunchedApp,
              ),
            );
          },
        );
      case RoutePaths.screen_NewContact:
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (context) {
            return ScreenNewContact();
          },
        );
      // case RoutePaths.screen_call_activity:
      // return MaterialPageRoute<String>(
      //   settings: settings,
      //   builder: (context) {
      //     return CallScreenWidget();
      //   },
      // );
      case RoutePaths.screen_chatPage:
        ArgChatPage agrument = settings.arguments as ArgChatPage;
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (context) {
            return BlocProvider(
              create: (context) => ChatPageCubit(socketChat, chatRepository, ticketRepo),
              child: ChatPage(
                flag: agrument.flag,
                chats: agrument.chat,
                idKey: agrument.key,
                avatar: agrument.avatar,
                idChat: agrument.idChat,
              ),
            );
          },
        );
      default:
        return _errorRoute();
    }
  }

  static void popUntil(String routeName) {
    navigatorKey.currentState!.popUntil(ModalRoute.withName(routeName));
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute<dynamic>(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('Unknown Route'),
        ),
        body: const Center(
          child: Text('Unknown Route'),
        ),
      ),
    );
  }
}

class RoutePaths {
  static const String screen_sigUp = '/sign-up';
  static const String screen_signIn = '/sign-in';
  static const String screen_home = '/home';
  static const String screen_ticketDetail = '/ticket_detail';
  static const String screen_ticketSeemore = '/ticket_seemore';
  static const String screen_chatDetail = '/chat_detail';
  static const String screen_messenger = '/messenger';
  static const String screen_contact = '/contact';
  static const String screen_contactProfile = '/contact_profile';
  static const String screen_NewContact = '/newcontact';
  static const String screen_inforContact = '/information_contact';
  static const String screen_notification = '/notification';
  static const String screen_setting = '/setting';
  static const String screen_createTicket = '/create_ticket';
  static const String screen_webView = '/webview';
  static const String screen_chatPage = '/chat_page';
  static const String screen_call_activity = '/callscreen';
  static const String screen_callingPage = '/callingPage';
}

class ScreenTrackingObserver extends NavigatorObserver {
  // Lưu trữ danh sách tên màn hình trong stack
  List<String> routeNames = [];
//final observer = Navigator.of(context).widget.navigatorObservers[0] as ScreenTrackingObserver;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    // Thêm tên màn hình vào danh sách
    routeNames.add(route.settings.name ?? 'Unknown');
    print("Pushed route: ${route.settings.name}");
    log("routeNames:: $routeNames");
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    // Loại bỏ màn hình khỏi danh sách khi pop
    routeNames.remove(route.settings.name);
    print("Popped route: ${route.settings.name}");
    log("routeNames:: $routeNames");
  }

  // Kiểm tra xem route có trong stack hay không
  bool isRouteInStack(String routeName) {
    log("routeNames:: $routeNames");
    return routeNames.contains(routeName);
  }
}
