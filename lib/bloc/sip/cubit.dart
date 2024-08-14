import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/utils/aes_cruypto.dart';

import '../../screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import '../../service/service_location.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../utils/action/debounce.dart';
import 'state.dart';

class SipCubit extends Cubit<SipState> implements MiFoneHelperListener {
  SipCubit() : super(SipState());

  static late SipCubit instance;

  static bool isCallOut = false;

  static List<SipListener> observes = [];

  String? selfExtension;
  MiFoneHelper helper = MiFoneHelper();

  static void addSipObserve(SipListener listener) {
    observes.add(listener);
  }

  @override
  Future<void> close() {
    helper.removeMiFoneHelperListener(this);
    return super.close();
  }

  static void initial() {
    instance = SipCubit();
  }

  void initCubit() {
    helper.addMiFoneHelperListener(this);
    registerSip();
  }

  Future<void> registerSip() async {
    SipInfo sipInfo = DecryptionUtil.getSipInfo();
    print("Register with: $sipInfo");

    String sipProxy = sipInfo.proxy;
    String port = sipInfo.port;
    selfExtension = sipInfo.extension;
    String password = sipInfo.password;
    String domain = sipInfo.domain;
    UaSettings settings = UaSettings();
    settings.webSocketUrl = "wss://$sipProxy:$port/wss";
    final Map<String, String> wsExtraHeaders = {'Origin': 'https://$sipProxy', 'Host': '$sipProxy:$port'};

    settings.domain = domain;
    settings.webSocketSettings.extraHeaders = wsExtraHeaders;
    settings.webSocketSettings.allowBadCertificate = true;
    settings.uri = "sip:$selfExtension@$domain";
    settings.authorizationUser = selfExtension;
    settings.password = password;
    settings.displayName = selfExtension;
    settings.userAgent = 'MiDesk App';
    settings.dtmfMode = DtmfMode.RFC2833;
    helper.start(settings);
  }

  Debouncer timer = Debouncer();
  @override
  void callStateChanged(Call call, CallState state) {
    print("Sip Cubit: callStateChanged: ${state.state}");
    observingCallState(state.state);
    if (state.state == CallStateEnum.CALL_INITIATION && !CallingPage.isOpening) {
      emit(SipIncomingCallState(call));
    }

    // TODO: implement callStateChanged
    print('CHECK CALL STATE:  ${call.remote_identity.toString()}');
    if (state.state == CallStateEnum.ENDED) {
      var dataId = SocketChat().getTicketCall;
      timer.run(() {
        print('data id ended call $dataId');
        Navigator.pushReplacement(locator<NavigationService>().navigatorKey.currentContext!,
            CupertinoPageRoute(builder: (context) => DetailTicketScreen(id: int.parse(dataId))));
      }, milisecon: 1500);
    } else {
      print('state.state.toString() ${state.state.toString()}');
      // if (state.state.toString() == 'CallStateEnum.CALL_INITIATION') {
      //   Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
      //       CupertinoPageRoute(builder: (context) => CallScreenWidget(helper, call, call.direction)));
      // }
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
  void registrationStateChanged(RegistrationState state) {
    // TODO: implement registrationStateChanged
    print("Sip Cubit: registrationStateChanged: ${state.state}");
    observingRegistrationState(state.state ?? RegistrationStateEnum.NONE);
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }

  void unregister() {
    print("unregister call::");
    helper.unregister(true);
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
