import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_information.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_edit_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';

import '../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';

class AppRoute {
  final ticketRepo = TicketRepository();
  final seemoreRepo = SeemoreRepository();
  Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutePaths.sc_ticket_detail:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            DetailTicketArgument arg =
                settings.arguments as DetailTicketArgument;
            return BlocProvider.value(
              value: BlocProvider.of<TicketDetailCubit>(context),
              child: DetailTicketScreen(
                  id: arg.id, titleTicket: arg.titleTicket, indexx: arg.index),
            );
          },
        );

      case RoutePaths.sc_ticket_seemore:
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            SeemoreArgument seemoreArgument =
                settings.arguments as SeemoreArgument;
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

      case RoutePaths.sc_information_contact:
        ScInforContactAgrument agrument =
            settings.arguments as ScInforContactAgrument;
        return CupertinoPageRoute(
          settings: settings,
          builder: (context) {
            return ScreenInformation(
                contact: agrument.contact, id: agrument.id);
          },
        );
    }
    return null;
  }
}

class ScInforContactAgrument {
  final Contact contact;
  final int id;

  ScInforContactAgrument({this.contact = const Contact.empty(), this.id = -1});
}

class SeemoreArgument {
  final String id;
  final bool checkPer;

  SeemoreArgument({this.id = '', this.checkPer = false});
}

class DetailTicketArgument {
  final int id;
  final String titleTicket;
  final int index;

  DetailTicketArgument({this.id = 0, this.titleTicket = '', this.index = -1});
}

class RoutePaths {
  static const String sc_sign_up = '/sign-up';

  static const String sc_sign_in = '/sign-in';

  static const String sc_home = '/home';

  static const String sc_ticket_detail = '/sc_ticket_detail';

  static const String sc_ticket_seemore = '/sc_ticket_seemore';

  static const String sc_messenger = '/sc_messenger';

  static const String sc_contact = '/sc_contact';

  static const String sc_contact_profile = '/sc_contact_profile';
  static const String sc_information_contact = '/sc_information_contact';

  static const String sc_notification = '/sc_notification';

  static const String sc_setting = '/sc_setting';

  static const String sc_create_ticket = '/sc_create_ticket';
}
