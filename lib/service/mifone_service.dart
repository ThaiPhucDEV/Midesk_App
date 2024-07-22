// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/service/socket/observerCall.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/common.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../respository/contacts_repository.dart';
import '../screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import '../screen/navigation/Argument/agrument.dart';
import '../screen/navigation/router.dart';
import '../utils/action/debounce.dart';

class MifoneService implements MiFoneHelperListener {
  static final MifoneService _instance = MifoneService._internal();

  MiFoneHelper? helper;

  MethodChannel channel = const MethodChannel("channel_check_flag");

  factory MifoneService() {
    return _instance;
  }

  static void init() async {
    _instance.helper = MiFoneHelper();
    _instance.helper!.addMiFoneHelperListener(_instance);
    await Common().getDevicePushTokenVoIP();
    CallService().initialize();
  }

  MifoneService._internal();

  static MifoneService get instance => _instance;

  RegistrationState? registerState;

  MiFoneHelper? get helpers => helper;

  RegistrationState? get state => registerState;

  CallState? callStated;

  CallState? get callState => callStated;

  late Call sCall;

  MifoneService._privateConstructor() {
    helper!.addMiFoneHelperListener(this);
  }

  Future<void> initial(Call call) async {
    sCall = call;
  }

  Future<bool> configSettings(
      {required String ext,
      required String sipProxy,
      required String port,
      required String domain,
      required String password,
      required String deviceName,
      required bool isPush,
      required String platform,
      required String appId,
      required String token}) async {
    bool _pushHeader = false;
    try {
      final Map<String, String> _wsExtraHeaders = {'Origin': 'https://$sipProxy', 'Host': '$sipProxy:$port'};
      UaSettings settings = UaSettings();
      settings.webSocketUrl = "wss://$sipProxy:$port/wss";
      settings.webSocketSettings.extraHeaders = _wsExtraHeaders;
      if (isPush != _pushHeader) {
        if (platform.contains('android')) {
          settings.registerParams.extraContactUriParams = <String, String>{
            'pn-provider': 'fcm',
            'pn-param': appId,
            'pn-prid': token
          };
        } else {
          settings.registerParams.extraContactUriParams = <String, String>{
            'pn-provider': 'apns',
            'pn-param': appId,
            'pn-prid': token
          };
        }
      }
      settings.dtmfMode = DtmfMode.RFC2833;
      settings.webSocketSettings.allowBadCertificate = true;
      settings.uri = "sip:$ext@$domain";
      settings.authorizationUser = ext;
      settings.password = password;
      settings.domain = domain;
      settings.displayName = ext;
      settings.userAgent = deviceName;
      helper!.start(settings);
      return Future.value(true);
    } catch (exception) {
      return Future.error(exception);
    }
  }

  Call? getCurrentCall() {
    return sCall;
  }

  String getStateRegistered() {
    String state = helper!.registerState.state.toString();
    return state;
  }

  Future<bool> makeCall({required String phone, bool voiceonly = false}) async {
    MediaStream mediaStream;

    final mediaConstraints = <String, dynamic>{'audio': true};

    mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    mediaStream.getAudioTracks().forEach((element) {
      element.enableSpeakerphone(false);
    });
    helper?.call(phone, voiceonly: voiceonly);

    return true;
  }

  void handleAccept() async {
    bool remoteHasVideo = sCall.remote_has_video;
    final mediaConstraints = <String, dynamic>{'audio': true, 'video': remoteHasVideo};
    MediaStream mediaStream;

    if (remoteHasVideo) {
      mediaStream = await navigator.mediaDevices.getDisplayMedia(mediaConstraints);
      mediaConstraints['video'] = false;
      MediaStream userStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
      mediaStream.addTrack(userStream.getAudioTracks()[0], addToNative: true);
    } else {
      mediaConstraints['video'] = remoteHasVideo;
      mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    }

    sCall.answer(helper!.buildCallOptions(!remoteHasVideo), mediaStream: mediaStream);
  }

  Future<void> unregister() async {
    helper!.unregister();
  }

  @override
  void callStateChanged(Call call, CallState state) async {
    // TODO: implement callStateChanged
    print('CHECK CALL STATE:  ${call.remote_identity.toString()}');

    MifoneService.instance.initial(call);
    SubjectCall subject = SubjectCall();
    // ObserverCall data = ContactsCubit(ContactsRepo());
    // var data = TicketDetailCubit(TicketRepository(), SeemoreRepository(), SocketChat());
    // subject.append(data);
    subject.notify("${state.state}");
    if (state.state == CallStateEnum.ENDED) {
      // Future.delayed(Duration(seconds: 2), () {
      Debouncer timer = Debouncer();
      var dataId = SocketChat().getTicketCall;
      timer.run(() {
        print('data id ended call $dataId');
        Navigator.pushReplacement(locator<NavigationService>().navigatorKey.currentContext!,
            MaterialPageRoute(builder: (context) => DetailTicketScreen(id: int.parse(dataId))));
      }, milisecon: 1500);

      // });
    } else {
      print('state.state.toString() ${state.state.toString()}');
      if (state.state.toString() == 'CallStateEnum.CALL_INITIATION') {
        Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
            MaterialPageRoute(builder: (context) => CallScreenWidget(helper, call, call.direction)));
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
  void registrationStateChanged(RegistrationState state) {
    print('log status register ${state.state}');
    // TODO: implement registrationStateChanged
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }

  void checkFlagChannel(Call call, CallState state) async {
    bool isIncomingFlag = await channel.invokeMethod("check_flag_incoming");
    if (isIncomingFlag == true) {
      //handleAccept();
      CallService().checkAndNavigationCallingPage(
          context: locator<NavigationService>().navigatorKey.currentContext!, sCall: call, helper: helper!);
    } else {
      if (state.state.toString() == 'CallStateEnum.CALL_INITIATION') {
        Navigator.push(locator<NavigationService>().navigatorKey.currentContext!,
            MaterialPageRoute(builder: (context) => CallScreenWidget(helper, call, call.direction)));
      }
    }
  }

  Future<bool> checkIncomingFlag() async {
    try {
      final bool isIncomingFlag = await channel.invokeMethod('check_flag_incoming');
      return isIncomingFlag;
    } on PlatformException catch (e) {
      print('Error: ${e.message}');
      return false;
    }
  }

  Future<void> setIncomingFlag(bool value) async {
    try {
      await channel.invokeMethod('check_flag_incoming', value);
    } on PlatformException catch (e) {
      print('Error: ${e.message}');
    }
  }
}
