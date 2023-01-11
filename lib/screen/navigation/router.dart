import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticketNew_bloc/ticket_new_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_information.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_Webview.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';

import '../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'Argument/agrument.dart';

class AppRoute {
  final ticketRepo = TicketRepository();
  final seemoreRepo = SeemoreRepository();
  Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutePaths.screen_ticketDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            ArgDetailTicket arg = settings.arguments as ArgDetailTicket;
            return BlocProvider.value(
              value: BlocProvider.of<TicketDetailCubit>(context),
              child: DetailTicketScreen(
                  id: arg.id, titleTicket: arg.titleTicket, indexx: arg.index),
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
            return BlocProvider.value(
              value: BlocProvider.of<ContactsCubit>(context),
              child:
                  ScreenInformation(contact: agrument.contact, id: agrument.id),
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
      case RoutePaths.screen_createTicket:
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  lazy: false,
                  create: (BuildContext context) =>
                      TicketNewCubit(ticketRepo: ticketRepo),
                  // value: BlocProvider.of<TicketNewCubit>(context),
                ),
                BlocProvider.value(
                  // lazy: false,
                  // create: (BuildContext context) =>
                  //     TicketDetailCubit(ticketRepo, seemoreRepo),
                  value: BlocProvider.of<TicketDetailCubit>(context),
                ),
              ],
              child: ScreenNewTicket(),
            );
          },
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
}
