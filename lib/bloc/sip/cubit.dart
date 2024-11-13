import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/chat_bloc/page/chat_page_cubit.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/service/call_service.dart';

import '../../screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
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

  Debouncer timer = Debouncer();
  @override
  void callStateChanged(Call call, CallState state) {
    print("Sip Cubit: callStateChanged: ${state.state}");
    currentCallState = state.state;
    observingCallState(state.state);
    print('CallingPage.isOpening ${CallingPage.isOpening}');
    if (state.state == CallStateEnum.CALL_INITIATION && !CallingPage.isOpening) {
      emit(SipIncomingCallState(call));
    }
    if (state.state == CallStateEnum.ACCEPTED) {
      Future.delayed(const Duration(milliseconds: 800), () {
        var dataId = SocketChat.idTicketCall;
        log('idTicketcall in cubit $dataId');
        if (dataId.isNotEmpty) {
          // dataId = '11292';ff
          var context = locator<NavigationService>().navigatorKey.currentContext!;
          var cubit = BlocProvider.of<HomeCubit>(context);
          timer.run(() {
            Navigator.push(context, CupertinoPageRoute(builder: (context) {
              if (CallingPageState.isOpenTicket) cubit.showDragCall('show');
              return DetailTicketScreen(id: int.parse(dataId));
            })).then((value) {
              Navigator.pop(context);
            });
          }, milisecon: 1000);
        } else {
          log('idTicketcall null :: $dataId');
        }
      });
    }
    if (state.state == CallStateEnum.ENDED) {
      var context = locator<NavigationService>().navigatorKey.currentContext!;
      var cubit = BlocProvider.of<HomeCubit>(context);

      if (CallingPageState.isOpenTicket) {
        log('openning ${CallingPageState.isOpenTicket}');
        cubit.showDragCall('hidden');
        CallingPage.isOpening = false;
        SocketChat.idTicketCall = '';
      } else {
        // Navigator.pop(context);
      }

      // var dataId = '';
      // var dataId = '11834';
      // var dataId = SocketChat.idTicketCall;
      // log('idTicketcall in cubit $dataId');
      // if (dataId.isNotEmpty) {
      //   // dataId = '11292';
      //   var context = locator<NavigationService>().navigatorKey.currentContext!;
      //   // var cubit = BlocProvider.of<HomeCubit>(context);
      //   timer.run(() {
      //     Navigator.push(context, CupertinoPageRoute(builder: (context) {
      //       // if (CallingPageState.isOpenTicket) cubit.showDragCall('show');
      //       return DetailTicketScreen(id: int.parse(dataId));
      //     })).then((value) {
      //       // Navigator.pop(context);
      //     });
      //   }, milisecon: 1000);
      // }
      // return;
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
