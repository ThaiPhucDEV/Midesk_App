import 'dart:io';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/libs/dart_sip/src/constants.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/service/call_service.dart';

import 'state.dart';

class CallCubit extends Cubit<AppCallState> implements MiFoneHelperListener {
  CallCubit({
    required this.isFromPusher,
    required this.isCallOut,
    required this.remoteTarget,
    this.currCall,
  }) : super(AppCallState()) {
    SipCubit.instance.helper.addMiFoneHelperListener(this);
  }

  Call? currCall;
  String remoteTarget;
  bool isCallOut;
  bool isFromPusher;
  int countTime = 0;
  bool isHold = false;
  bool isMute = false;
  bool isEnableSpeaker = false;
  late MediaStream _localStream;
  Timer? _timer;

  Future<void> init() async {
    if (isCallOut) {
      CallService.makeCall(
        phone: remoteTarget,
        voiceOnly: true,
        helper: SipCubit.instance.helper,
      );
    }
    if (isFromPusher) {
      CallService.registerSip(helper: SipCubit.instance.helper);
    }
  }

  @override
  Future<void> close() {
    SipCubit.instance.helper.removeMiFoneHelperListener(this);
    return super.close();
  }

  void buildWave() {
    emit(BuildWaveState());
  }

  void toggleHold() {
    isHold = !isHold;
    if (isHold) {
      currCall!.hold();
    } else {
      currCall!.unhold();
    }
    emit(BuildOptionCallState());
  }

  void toggleMute() {
    isMute = !isMute;
    if (isMute) {
      currCall!.mute();
    } else {
      currCall!.unmute();
    }
    emit(BuildOptionCallState());
  }

  void declineCall() async {
    print("declineCall ::");
    await disableFlagIncoming();
    if (currCall != null) {
      currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
    }
  }

  void cancelCall() async {
    print("cancelCall ::");
    await disableFlagIncoming();

    if (currCall != null) {
      currCall!.hangup();
    } else {
      SipCubit.instance.helper.terminateSessions({});
    }
  }

  void acceptCall() {
    CallService.handleAcceptCall(
      call: currCall!,
      isEnableSpeaker: isEnableSpeaker,
    );
  }

  void toggleSpeaker() async {
    isEnableSpeaker = !isEnableSpeaker;
    _localStream = await navigator.mediaDevices.getUserMedia({"audio": true});
    final list = _localStream.getAudioTracks();
    for (var e in list) {
      e.enableSpeakerphone(isEnableSpeaker);
    }
    emit(BuildOptionCallState());
  }

  @override
  void callStateChanged(Call call, CallState state) async {
    print("Call Cubit: callStateChanged: ${state.state}");
    currCall = call;
    if (state.state == CallStateEnum.PROGRESS) {
      // if (isAnswerCall) {
      //   handleAcceptCall(call: currCall!);
      // }
      // if (isDeclineCall) {
      //   currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
      // }
    } else if (state.state == CallStateEnum.ENDED || state.state == CallStateEnum.FAILED) {
      if (_timer != null) _timer!.cancel();
      await disableFlagIncoming();
      // if (isIncomingFlag || isIncomingFromFCM) {
      //   await CallKeep.instance.endAllCalls();
      //   if (isIncomingFlag && !isAnswerCall && !isDeclineCall) {
      //     final callKeepBaseConfig = CallKeepBaseConfig(
      //       appName: 'MiDesk',
      //       androidConfig: CallKeepAndroidConfig(
      //         logo: 'mipmap/launcher_icon',
      //         accentColor: "#FF006766",
      //         notificationIcon: 'mipmap/launcher_icon',
      //       ),
      //       iosConfig: CallKeepIosConfig(
      //           iconName: 'Icon', maximumCallGroups: 1, handleType: CallKitHandleType.generic),
      //     );
      //     var uuid = const Uuid().v4();
      //     final config = CallKeepIncomingConfig.fromBaseConfig(
      //       config: callKeepBaseConfig,
      //       uuid: uuid,
      //       contentTitle: PreferenceUtils.getString(PrefKeyUtils.prevDisplayName) ?? 'Unknow',
      //       hasVideo: false,
      //       handle: PrefUtils.instance.getString(PrefKeyUtils.prevCallNum) ?? 'Unknow',
      //       callerName: PrefUtils.instance.getString(PrefKeyUtils.prevDisplayName) ?? 'Unknow',
      //     );
      //     await CallKeep.instance.showMissCallNotification(config);
      //   }
      //   helper.unregister(true);
      // }
      SipCubit.instance.helper.removeMiFoneHelperListener(this);
      emit(AppCallingState(AppCallingStateEnum.end));
    } else if (state.state == CallStateEnum.ACCEPTED) {
      emit(TimerSate("Connecting..."));
      emit(AppCallingState(AppCallingStateEnum.answer));
      startTimer();
    } else if (state.state == CallStateEnum.STREAM) {
      Future.delayed(const Duration(milliseconds: 500), () async {
        final mediaConstraints = <String, dynamic>{'audio': true};
        _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
        final listAU = _localStream.getAudioTracks();
        for (var e in listAU) {
          e.enableSpeakerphone(isEnableSpeaker);
        }
      });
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

  Future<void> disableFlagIncoming() async {
    if (Platform.isAndroid) {
      await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
      // await AppMethodChannel.instance.invokeMethod(MethodKey.disableFlagAnswer);
    } else {
      // await AppMethodChannel.instance.invokeMethod(MethodKey.disableFlagIncoming);
    }
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countTime++;
      int m = countTime ~/ 60;
      int s = countTime % 60;
      String durationString = '${(m < 10) ? '0$m' : m}:${(s < 10) ? '0$s' : s}';
      if (!_timer!.isActive) return;
      emit(TimerSate(durationString));
    });
  }
}
