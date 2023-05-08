import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/utils/preference_utils.dart';

class ConnectedRTCService implements SipUaHelperListener {
  late final SIPUAHelper? helper = SIPUAHelper();

  RegistrationState? registerState;

  SIPUAHelper? get helpers => helper;

  RegistrationState? get state => registerState;

  connectSIP(
      {required routerProxy,
      required webHost,
      required webSocketUrl,
      required sip_uri,
      required auth_user,
      required display_name,
      required password}) async {
    final Map<String, String> _wsExtraHeaders = {
      'Origin': '$routerProxy',
      'Host': '$webHost'
    };
    try {
      UaSettings settings = UaSettings();
      settings.webSocketUrl = "$webSocketUrl";
      settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
      settings.webSocketSettings.allowBadCertificate = true;
      settings.uri = "$sip_uri";
      settings.authorizationUser = "$auth_user"; // extension
      settings.password = "$password";
      settings.displayName = "$display_name";
      settings.userAgent = 'Sip Client';
      settings.dtmfMode = DtmfMode.RFC2833;
      helper!.start(settings);
      print("SIP UA STARTED");
    } catch (e) {
      print(e);
      print("SIP UA FAILED");
    }
  }

  void initial(
      {required routerProxy,
      required webHost,
      required webSocketUrl,
      required sip_uri,
      required auth_user,
      required display_name,
      required password}) {
    final Map<String, String> _wsExtraHeaders = {
      'Origin': '$routerProxy',
      'Host': '$webHost'
    };
    try {
      UaSettings settings = UaSettings();
      settings.webSocketUrl = "$webSocketUrl";
      settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
      settings.webSocketSettings.allowBadCertificate = true;
      settings.uri = "$sip_uri";
      settings.authorizationUser = "$auth_user"; // extension
      settings.password = "$password";
      settings.displayName = "$display_name";
      settings.userAgent = 'Sip Client';
      settings.dtmfMode = DtmfMode.RFC2833;
      helper!.start(settings);
      print("SIP UA STARTED");
    } catch (e) {
      print(e);
      print("SIP UA FAILED");
    }
  }

  String getRegistrationState() {
    return EnumHelper.getName(helper!.registerState.state);
  }

  void handlerCallOut({required dest, required voiceonly}) async {
    final mediaConstraints = <String, dynamic>{'audio': true, 'video': true};

    MediaStream mediaStream;

    if (kIsWeb && voiceonly!) {
      mediaStream =
          await navigator.mediaDevices.getDisplayMedia(mediaConstraints);
      mediaConstraints['video'] = false;
      MediaStream userStream =
          await navigator.mediaDevices.getUserMedia(mediaConstraints);
      mediaStream.addTrack(userStream.getAudioTracks()[0], addToNative: true);
    } else {
      mediaConstraints['video'] = voiceonly!;
      mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    }

    helper!.call(dest, voiceonly: voiceonly, mediaStream: mediaStream);
    PreferenceUtils.setString('dest', dest);
    print("SIP CALLED");
    return null;
  }

  void removeHelper() {
    helper?.removeSipUaHelperListener(this);
  }

  @override
  void callStateChanged(Call call, CallState state) {
    // TODO: implement callStateChanged
  }

  @override
  void onNewMessage(SIPMessageRequest msg) {
    // TODO: implement onNewMessage
  }

  @override
  void onNewNotify(Notify ntf) {
    // TODO: implement onNewNotify
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    // TODO: implement registrationStateChanged
    registerState = state;
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }
}
