// ignore_for_file: use_build_context_synchronously, empty_catches

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/app_method_channel.dart';
import 'package:midesk/utils/preference_utils.dart';

import 'libs/dart_sip/src/mifone_helper.dart';

class CallService {
  static Future<void> makeCall({
    required String phone,
    bool voiceOnly = false,
    required MiFoneHelper helper,
  }) async {
    final mediaConstraints = <String, dynamic>{'audio': true};
    MediaStream localStream =
        await navigator.mediaDevices.getUserMedia(mediaConstraints);
    final listAU = localStream.getAudioTracks();
    for (var e in listAU) {
      e.enableSpeakerphone(false);
    }
    helper.call(phone, voiceonly: voiceOnly, mediaStream: localStream);
  }

  static Future<void> referCall(
      {String? transferTarget, required MiFoneHelper helper}) async {}
  static Future<void> handleAcceptCall({
    required Call call,
    bool isEnableSpeaker = false,
  }) async {
    final mediaConstraints = <String, dynamic>{'audio': true};
    MediaStream localStream =
        await navigator.mediaDevices.getUserMedia(mediaConstraints);
    final listAU = localStream.getAudioTracks();
    for (var e in listAU) {
      e.enableSpeakerphone(isEnableSpeaker);
    }
    call.answer(SipCubit.instance.helper.buildCallOptions(true),
        mediaStream: localStream);
  }

  static SipInfo? getInfoSip() {
    return DecryptionUtil.getSipInfo();
  }

  static Future<void> disableFlagIncoming() async {
    if (Platform.isAndroid) {
      await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
    } else {
      await AppMethodChannel.instance
          .invokeMethod(MethodKey.disableFlagIncoming);
    }
  }

  static Future<void> registerSip({
    Function? onSipNone,
    required MiFoneHelper helper,
  }) async {
    print('call to register');
    SipInfo? sipInfo = DecryptionUtil.getSipInfo();
    if (sipInfo == null) {
      if (onSipNone != null) onSipNone();
      return;
    }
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
    settings.sessionTimers = false;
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

  static Future<void> closeApp() async {
    await disableFlagIncoming();
    if (Platform.isAndroid) {
      await SystemNavigator.pop(animated: true);
      exit(0);
    } else {
      await AppMethodChannel.instance.invokeMethod(MethodKey.closeApp);
    }
  }
}
