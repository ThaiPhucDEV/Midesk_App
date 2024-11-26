import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/call/state.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/export_home.dart';
import 'package:midesk/service/call_service.dart';

import '../../repositories/contacts_repository.dart';
import '../../repositories/seemore_repository.dart';
import '../../repositories/ticket_repository.dart';
import '../../screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../screen/navigation/Argument/agrument.dart';
import '../../screen/navigation/router.dart';
import '../../service/libs/dart_sip/src/mifone_helper.dart';
import '../../service/service_singleton.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../utils/action/debounce.dart';
import 'state.dart';

class SipCubit extends Cubit<SipState> implements MiFoneHelperListener {
  SipCubit() : super(SipState());

  static late SipCubit instance;
  bool isBlockLife = false;

  static bool isCallOut = false;
  bool isOpenInFile = false;

  static List<SipListener> observes = [];

  static SipInfo? sipInfo;
  String? selfExtension;
  MiFoneHelper helper = MiFoneHelper();

  static void addSipObserve(SipListener listener) {
    observes.add(listener);
  }

  @override
  Future<void> close() {
    print("Sip cubit closed");
    helper.removeMiFoneHelperListener(this);
    return super.close();
  }

  static void initial() {
    instance = SipCubit();
  }

  void initCubit() {
    helper.addMiFoneHelperListener(this);
    CallService.registerSip();
  }

  bool isFromMinimizeState = false;

  void unregister({bool isFromMinimizeState = false}) {
    this.isFromMinimizeState = isFromMinimizeState;
    helper.unregister();
  }

  static CallStateEnum currentCallState = CallStateEnum.NONE;
  static bool getStateCall() {
    var dd = currentCallState == CallStateEnum.CONFIRMED || currentCallState == CallStateEnum.STREAM;
    print('currentCallState for Ticket Detail :: $dd');
    return dd;
  }

  static int lengthPhone = 0;
  Debouncer timer = Debouncer();
  @override
  void callStateChanged(Call call, CallState state) {
    lengthPhone = call.remote_identity!.length;
    print("Sip Cubit: callStateChanged: ${state.state}");
    currentCallState = state.state;
    observingCallState(state.state);
    print('CallingPage.isOpening ${CallingPage.isOpening}');
    if (state.state == CallStateEnum.CALL_INITIATION && !CallingPage.isOpening) {
      SocketChat.idTicketCall = '';
      emit(SipIncomingCallState(call));
    }
    if (state.state == CallStateEnum.ACCEPTED) {
      var context = locator<NavigationService>().navigatorKey.currentContext!;
      var cubit = BlocProvider.of<HomeCubit>(context);
      CallingPageState.isOpenTicket = true;

      Future.delayed(const Duration(milliseconds: 800), () {
        // String dataId = '11292';
        String dataId = SocketChat.idTicketCall;
        log('idTicketcall in cubit $dataId ${TicketDetailCubit.isClick2Call}');
        if (dataId.isNotEmpty) {
          log('idTicketcall isNotEmpty $dataId');
          final seemoreRepo = SeemoreRepository();
          final ticketRepo = TicketRepository();
          final socketChat = SocketChat();
          Navigator.pop(context);
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.push(context, MaterialPageRoute(builder: (context) {
              // && !TicketDetailCubit.isClick2Call
              var openScreen = BlocProvider<TicketDetailCubit>(
                  create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat), child: DetailTicketScreen(id: int.parse(dataId)));

              return openScreen;
            }));
            if (CallingPageState.isOpenTicket && lengthPhone > 4) cubit.showDragCall('show');
          });
          // if (CallingPageState.isOpenTicket && lengthPhone > 4 && !TicketDetailCubit.isClick2Call) cubit.showDragCall('show')
        }
      });
    }
    if (state.state == CallStateEnum.ENDED) {
      String dataId = SocketChat.idTicketCall;
      var context = locator<NavigationService>().navigatorKey.currentContext!;
      var cubit = BlocProvider.of<HomeCubit>(context);
      // final seemoreRepo = SeemoreRepository();
      // final ticketRepo = TicketRepository();
      // final socketChat = SocketChat();
      //
      // String dataId = SocketChat.idTicketCall;
      // String dataIdAgent = SocketChat.idAgentCall;
      // String idAgentFromCall = "${locator.get<UserLocator>().getId()}";
      //
      // print("print idAgentFromCall $idAgentFromCall ::: $dataIdAgent");
      //
      // if (dataId.isNotEmpty && dataIdAgent == idAgentFromCall) {
      //   print("print idAgentFromCall2 $idAgentFromCall ::: $dataIdAgent");
      //   Navigator.push(context, MaterialPageRoute(builder: (context) {
      //     SocketChat.idAgentCall = '';
      //     SocketChat.idTicketCall = '';
      //     return BlocProvider<TicketDetailCubit>(
      //       create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat),
      //       child: DetailTicketScreen(id: int.parse(dataId)),
      //     );
      //   })).whenComplete(() {
      //     Navigator.pop(context);
      //   });
      // } else {
      //   Navigator.pop(context);
      // }
      // else
      // else {
      // if (TicketDetailCubit.isClick2Call) Navigator.pop(context);
//      SocketChat.idTicketCall = '';

      // if (CallingPageState.isOpenTicket && SipCubit.lengthPhone >= 4) {
      //   cubit.showDragCall('hidden');
      //   CallingPage.isOpening = false;
      //   return;
      // }

      // // if (CallingPageState.isOpenTicket) {
      // //   log('openning ${CallingPageState.isOpenTicket}');
      // //   CallingPage.isOpening = false;
      // // }
      // CallingPageState.callCubit.disposeWave();
      // isNewScreen = true;
      //   SocketChat.idTicketCall = '';
      //   print('id when end call ${SocketChat.idTicketCall}');
      //   var context = locator<NavigationService>().navigatorKey.currentContext!;
      //   var cubit = BlocProvider.of<HomeCubit>(context);
      //

      if (TicketDetailCubit.isClick2Call) {
        TicketDetailCubit.isClick2Call = false;
      }
      if (CallingPageState.isOpenTicket && lengthPhone > 4 && !TicketDetailCubit.isClick2Call && dataId.isNotEmpty) {
        log('openning ${CallingPageState.isOpenTicket}');
        cubit.showDragCall('hidden');
        CallingPage.isOpening = false;
      } else {
        Navigator.pop(context);
      }
      CallingPageState.callCubit.disposeWave();
    }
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
  void registrationStateChanged(RegistrationState state) async {
    // TODO: implement registrationStateChanged
    print("Sip Cubit: registrationStateChanged: ${state.state}");
    observingRegistrationState(state.state ?? RegistrationStateEnum.NONE);
    if (state.state == RegistrationStateEnum.UNREGISTERED && isFromMinimizeState) {
      CallService.closeApp();
    }
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }

  void observingRegistrationState(RegistrationStateEnum state) {
    for (var e in observes) {
      e.onRegistrationStateChanged(state);
    }
  }

  void observingCallState(CallStateEnum state) {
    for (var e in observes) {
      e.onCallStateChange(state);
    }
  }
}
