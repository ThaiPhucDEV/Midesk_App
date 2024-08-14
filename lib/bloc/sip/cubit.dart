import 'package:bloc/bloc.dart';
import 'package:midesk/core/sip_observe.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/utils/aes_cruypto.dart';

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
    final Map<String, String> wsExtraHeaders = {
      'Origin': 'https://$sipProxy',
      'Host': '$sipProxy:$port'
    };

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

  @override
  void callStateChanged(Call call, CallState state) {
    print("Sip Cubit: callStateChanged: ${state.state}");
    observingCallState(state.state);
    if (state.state == CallStateEnum.CALL_INITIATION && !CallingPage.isOpening) {
      emit(SipIncomingCallState(call));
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
