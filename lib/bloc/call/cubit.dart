import 'package:bloc/bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/utils/aes_cruypto.dart';

import 'state.dart';

class CallCubit extends Cubit<AppCallState> implements MiFoneHelperListener {
  CallCubit({
    required this.isFromPusher,
    required this.isCallOut,
    required this.remoteTarget,
    required this.helper,
  }) : super(AppCallState()) {
    helper.addMiFoneHelperListener(this);
  }

  MiFoneHelper helper;
  String remoteTarget;
  bool isCallOut;
  bool isFromPusher;
  bool isHold = false;
  bool isMute = false;
  bool isEnableSpeaker = false;
  int countStream = 0;
  late MediaStream _localStream;

  Future<void> init() async {
    if (isCallOut) {
      makeCall(phone: remoteTarget, voiceOnly: true);
    }
    if (isFromPusher) {
      registerSip();
    }
  }

  Future<void> makeCall({required String phone, bool voiceOnly = false}) async {
    countStream = 0;
    final mediaConstraints = <String, dynamic>{'audio': true};
    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    final listAU = _localStream.getAudioTracks();
    for (var e in listAU) {
      e.enableSpeakerphone(false);
    }
    helper.call(phone, voiceonly: voiceOnly, mediaStream: _localStream);
  }

  Future<void> handleAcceptCall({required Call call}) async {
    final mediaConstraints = <String, dynamic>{'audio': true};
    _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    final listAU = _localStream.getAudioTracks();
    for (var e in listAU) {
      e.enableSpeakerphone(isEnableSpeaker);
    }
    call.answer(helper.buildCallOptions(true), mediaStream: _localStream);
  }

  @override
  Future<void> close() {
    helper.removeMiFoneHelperListener(this);
    return super.close();
  }

  void buildWave() {
    emit(BuildWaveState());
  }

  void toggleHold() {}

  void toggleMute() {}

  void declineCall() {}

  void cancelCall() {}

  void acceptCall() {}

  void toggleSpeaker() {}

  Future<void> registerSip() async {
    SipInfo sipInfo = DecryptionUtil.getSipInfo();
    String sipProxy = sipInfo.proxy;
    String port = sipInfo.port;
    String ext = sipInfo.extension;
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
    settings.uri = "sip:$ext@$domain";
    settings.authorizationUser = ext;
    settings.password = password;
    settings.displayName = ext;
    settings.userAgent = 'MiDesk App';
    settings.dtmfMode = DtmfMode.RFC2833;
    helper.start(settings);
  }

  @override
  void callStateChanged(Call call, CallState state) {
    print("Call Cubit: callStateChanged: ${state.state}");
    if ([CallStateEnum.FAILED, CallStateEnum.ENDED].contains(state.state)) {
      emit(AppCallingState(AppCallingStateEnum.end));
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
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }
}
