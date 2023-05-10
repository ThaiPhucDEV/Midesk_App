import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/src/sip_ua_helper.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_information.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_new_contact.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_Webview.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';

import '../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'Argument/agrument.dart';

typedef PageContentBuilder = Widget Function(
    [SIPUAHelper? helper, Object? arguments]);

class AppRoute {
  final ticketRepo = TicketRepository();
  final userRepo = UserRepository();
  final seemoreRepo = SeemoreRepository();
  final contactRepo = ContactsRepo();
  final SIPUAHelper helper = SIPUAHelper();

 

  Route<dynamic>? generateRoute(RouteSettings settings) {
    final TicketNewCubit cubit = TicketNewCubit(ticketRepo: ticketRepo);
    switch (settings.name) {
      case RoutePaths.screen_ticketDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgDetailTicket arg = settings.arguments as ArgDetailTicket;
            return BlocProvider(
              create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo),
              child: DetailTicketScreen(
                  id: arg.id, indexx: arg.index, isDeleted: arg.isDeleted),
            );
          },
        );

      case RoutePaths.screen_ticketSeemore:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgSeemore seemoreArgument = settings.arguments as ArgSeemore;
            return BlocProvider.value(
              //get value từ cubit ở screen1 và hiển thị ở screen2
              value: BlocProvider.of<TicketsCubit>(context),
              child: SeemoreScreen(
                id: seemoreArgument.id,
                checkPer: seemoreArgument.checkPer,
              ),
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
              child:
                  ScreenInformation(helper, id: agrument.id),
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
              child: ScreenNewTicket(
                  newContact: argNewTicket.newContact,
                  newScreen: argNewTicket.newScreen),
            );
          },
        );
      case RoutePaths.screen_NewContact:
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (context) {
            return const ScreenNewContact();
          },
        );
      case RoutePaths.screen_callContent:
        return CupertinoPageRoute<Widget>(
          settings: settings,
            builder: (context) =>
                CallScreenWidget(helper, settings.arguments as Call?)
        );
    }
    return null;
  }
}

class RoutePaths {
  static const String screen_sigUp = '/sign-up';
  static const String screen_signIn = '/sign-in';
  static const String screen_home = '/home';
  static const String screen_ticketDetail = '/ticket_detail';
  static const String screen_ticketSeemore = '/ticket_seemore';
  static const String screen_messenger = '/messenger';
  static const String screen_contact = '/contact';
  static const String screen_contactProfile = '/contact_profile';
  static const String screen_NewContact = '/newcontact';
  static const String screen_inforContact = '/information_contact';
  static const String screen_notification = '/notification';
  static const String screen_setting = '/setting';
  static const String screen_createTicket = '/create_ticket';
  static const String screen_webView = '/webview';
  static const String screen_callContent = '/callscreen';
}
