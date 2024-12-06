import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/call/cubit.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/export_home.dart';
import 'package:midesk/service/call_service.dart';
import '../../repositories/seemore_repository.dart';
import '../../repositories/ticket_repository.dart';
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

  static List<int> listContextTransfer = [];
  static List<int> listContextKeyboard = [];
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

    var context = locator<NavigationService>().navigatorKey.currentContext!;
    // Navigator.pop(context);
    var cubit = BlocProvider.of<HomeCubit>(context);

    if (state.state == CallStateEnum.CALL_INITIATION && !CallingPage.isOpening) {
      SocketChat.idTicketCall = '';
      emit(SipIncomingCallState(call));
    }
    if (state.state == CallStateEnum.ACCEPTED) {
      CallingPageState.isOpenTicket = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        var dd = SipCubit.listContextKeyboard;
        if (dd.isNotEmpty) {
          for (var item in dd) {
            Navigator.pop(context);
            print('close context');
          }
          listContextKeyboard = [];
        }
        if (CallingPageState.isOpenTicket && TicketDetailCubit.isClick2Call && lengthPhone > 4) {
          Navigator.pop(context);
          cubit.showDragCall('show');
          return;
        }
        //  String dataId = '11292';
        String dataId = SocketChat.idTicketCall;
        // log('idTicketcall in cubit $dataId ${TicketDetailCubit.isClick2Call}');
        if (dataId.isNotEmpty) {
          log('idTicketcall isNotEmpty $dataId');
          final seemoreRepo = SeemoreRepository();
          final ticketRepo = TicketRepository();
          final socketChat = SocketChat();
          Navigator.pop(context);
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.push(context, MaterialPageRoute(builder: (context) {
              return BlocProvider<TicketDetailCubit>(
                  create: (context) => TicketDetailCubit(ticketRepo, seemoreRepo, socketChat), child: ScreenTicketDetail(id: int.parse(dataId)));
            }));
            if (CallingPageState.isOpenTicket && lengthPhone > 4) cubit.showDragCall('show');
          });
          CallingPageState.callCubit.disposeWave();
          // if (CallingPageState.isOpenTicket && lengthPhone > 4 && !TicketDetailCubit.isClick2Call) cubit.showDragCall('show')
        }
      });
    }
    if (state.state == CallStateEnum.ENDED) {
      CallingPageState.callCubit.disposeWave();
      //  String dataId = '323';
      String dataId = SocketChat.idTicketCall;
      if (listContextTransfer.isNotEmpty || listContextKeyboard.isNotEmpty) {
        List<int> newContext = listContextTransfer.toList();
        newContext.addAll(listContextKeyboard);
        for (var i in newContext) {
          print("close extension");
          Navigator.pop(context);
        }
        cubit.showDragCall('hidden');
        CallingPage.isOpening = false;
        listContextTransfer = [];
        listContextKeyboard = [];
        return;
      }
      if (CallingPageState.isOpenTicket && TicketDetailCubit.isClick2Call) {
        cubit.showDragCall('hidden');
        TicketDetailCubit.isClick2Call = false;
        return;
      }
      if (CallingPageState.isOpenTicket && lengthPhone > 4 && dataId.isNotEmpty && !CallCubit.isReferCall) {
        log('openning ${CallingPageState.isOpenTicket}');
        cubit.showDragCall('hidden');
        CallingPage.isOpening = false;
      } else {
        Navigator.pop(context);
      }
      CallingPageState.callCubit.disposeWave();
    } else if (state.state == CallStateEnum.FAILED) {
      print('end call11 ${state.state}');
      if (listContextKeyboard.isNotEmpty) {
        for (var i in listContextKeyboard) {
          Navigator.pop(context);
          print('close context keyboard::');
        }
        cubit.showDragCall('hidden');
        CallingPage.isOpening = false;
        listContextKeyboard = [];
        Navigator.pop(context);
      } else {
        Navigator.pop(context);
      }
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
    print("Sip Cubit: registrationStateChanged: ${state.state} isFromMinimizeState :$isFromMinimizeState");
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
