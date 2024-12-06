import 'dart:developer';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/app_method_channel.dart';
import 'package:mitek_callkeep/mitek_callkeep.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../service/libs/dart_sip/src/constants.dart';
import '../../service/libs/dart_sip/src/mifone_helper.dart';
import 'state.dart';

abstract class ObserveTimer {
  void onDurationTimer(String timer);
}

class CallCubit extends Cubit<AppCallState> implements MiFoneHelperListener {
  CallCubit() : super(AppCallState()) {
    SipCubit.instance.helper.addMiFoneHelperListener(this);
  }
  static List<ObserveTimer> observers = [];
  Call? currCall;
  late String remoteTarget;
  late bool isCallOut;
  late bool isLaunchedApp;
  final assetsAudioPlayer = AudioPlayer();
  bool isFromPusher = false;
  static bool isReferCall = false;
  int countTime = 0;
  bool isHold = false;
  bool isMute = false;
  bool isEnableSpeaker = false;
  bool isAnswerCall = false;
  bool isDeclineCall = false;
  bool isEndCallFromSocket = false;
  bool isAnsweredCall = false;
  late MediaStream _localStream;
  Timer? _timer;
  late Timer timerTimeOut;
  bool isTimeOut = false;

  void notifyTimer(String timer) {
    for (var e in observers) {
      e.onDurationTimer(timer);
    }
  }

  ///isOpen means the ticket details are open
  // bool isOpen = false;

  Future<bool> checkIncomingFlag() async {
    if (Platform.isAndroid) {
      bool isIncomingFlag = PreferenceUtils.getBool(PrefKey.isIncomingFromFCM) ?? false;
      return isIncomingFlag;
    } else {
      bool isIncomingFlag = await AppMethodChannel.instance.invokeMethod('check_flag_incoming');
      return isIncomingFlag;
    }
  }

  // refer call
  void referCall(String target) {
    print('click to refer $target ');
    isReferCall = true;
    currCall?.refer(target);
  }

  Future<void> init({
    required bool isFromPusher,
    required bool isCallOut,
    required String remoteTarget,
    String durationString = '',
    required bool isLaunchedApp,
    bool backScreen = false,
    Call? currCall,
  }) async {
    this.isFromPusher = isFromPusher;
    this.isCallOut = isCallOut;
    this.remoteTarget = remoteTarget;
    this.isLaunchedApp = isLaunchedApp;
    this.currCall = currCall;
    if (backScreen) {
      // emit(TimerSate(durationString));
      emit(AppCallingState(AppCallingStateEnum.answer));
      return;
    }
    if (!isFromPusher) {
      emit(AppCallingState(isCallOut ? AppCallingStateEnum.callOut : AppCallingStateEnum.incoming));
    }
    countTime = 0;
    isHold = false;
    isMute = false;
    isEnableSpeaker = false;
    isAnswerCall = false;
    isDeclineCall = false;
    isEndCallFromSocket = false;
    isAnsweredCall = false;
    _timer = null;
    isTimeOut = false;
    SocketChat.idTicketCall = '';
    isReferCall = false;
    print('init data idTicket ${SocketChat.idTicketCall}');
    assetsAudioPlayer.setReleaseMode(ReleaseMode.loop);
    if (isCallOut && !isFromPusher) {
      CallService.makeCall(
        phone: remoteTarget,
        voiceOnly: true,
        helper: SipCubit.instance.helper,
      );
    }
    if (Platform.isAndroid) {
      AppMethodChannel.instance.invokeMethod(MethodKey.startService);
    }
    if (isFromPusher) {
      if (Platform.isIOS) {
        String url = 'https://call-app-dev.mitek.vn';
        IO.Socket socket = IO.io(
          url,
          IO.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
        );
        socket.connect();
        socket.onConnect((_) {
          print("DA KET NOI SOCKET-------->>");
          SipInfo sipInfo = DecryptionUtil.getSipInfo()!;
          String token = PreferenceUtils.getString(PrefKey.fcmToken) ?? '';
          // String info = md5.convert(utf8.encode(profile.extension + token)).toString();
          socket.on('addedRoom', (data) {
            print("DA addedRoom SOCKET-------->>");
          });
          socket.on('endCall', (data) async {
            print("SOCKET ENDCALLLLLLL-------->>");
            isAnsweredCall = data['isAnswered'] == true;
            isEndCallFromSocket = true;
            if (!isAnsweredCall) {
              await AppMethodChannel.instance.invokeMethod(MethodKey.missedCall);
            }
            if (currCall != null) {
              currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
            } else {
              await CallKeep.instance.endAllCalls();
            }
          });
          socket.emit('initRoom', {'exten': sipInfo.extension, 'fcmToken': token});
          print("DA initRoom SOCKET-------->>");
        });
        CallKeep.instance.onEvent.listen((event) async {
          print("IOS CK: ${event?.type}");
          if (event == null) return;
          switch (event.type) {
            case CallKeepEventType.callAccept:
              if (currCall != null) {
                CallService.handleAcceptCall(call: currCall!);
              }
              isAnswerCall = true;
              break;
            case CallKeepEventType.callDecline:
              if (isEndCallFromSocket) {
                await disableFlagIncoming();
                SipCubit.instance.helper.unregister();
                return;
              }
              if (currCall != null) {
                currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
              } else {
                isDeclineCall = true;
              }
              break;
            case CallKeepEventType.callEnded:
              currCall!.hangup();
              break;
            case CallKeepEventType.callTimedOut:
              await disableFlagIncoming();
              SipCubit.instance.helper.unregister(true);
              break;
            default:
              break;
          }
        });
      }
      Duration timeOut;
      timeOut = const Duration(seconds: timeOutCall);
      timerTimeOut = Timer.periodic(timeOut, (timer) async {
        isTimeOut = true;
        if (currCall == null) {
          if (isAnswerCall) {
            emit(AppCallingState(AppCallingStateEnum.end));
          } else {
            SipCubit.instance.helper.unregister(true);
          }
        }

        timerTimeOut.cancel();
      });
    } else {
      if (!isCallOut && !isFromPusher) {
        playAudio("audios/incoming-sound.mp3");
      }
    }
  }

  @override
  Future<void> close() {
    print("DA DONG CIUBUT");
    SipCubit.instance.helper.removeMiFoneHelperListener(this);
    return super.close();
  }

  bool isDisposed = false;
  void playAudio(String path) {
    assetsAudioPlayer.play(
      AssetSource(path),
      volume: 1,
    );
  }

  void buildWave() {
    if (isDisposed) return;
    emit(BuildWaveState());
  }

//dispose function
  disposeWave({bool data = true}) {
    isDisposed = data;
    print('disposeWave $isDisposed');
  }

  ///handle DTMF
  void sendDTMF(String target) {
    print("SendDTMF $target");
    currCall!.sendDTMF(target);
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
      print("declineCall hangup ::");
    }
  }

  void cancelCall() async {
    print("cancelCall ::");
    await disableFlagIncoming();

    if (currCall != null) {
      print("hangup ::");
      currCall!.hangup();
    } else {
      SipCubit.instance.helper.terminateSessions({});
    }
  }

  void acceptCall() {
    CallingPageState.callCubit.disposeWave();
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
      if (isFromPusher) {
        if (Platform.isAndroid && !isLaunchedApp) {
          CallService.handleAcceptCall(call: currCall!, isEnableSpeaker: isEnableSpeaker);
        } else {
          if (isAnswerCall) {
            CallService.handleAcceptCall(call: currCall!, isEnableSpeaker: isEnableSpeaker);
          }
          if (isDeclineCall) {
            isDeclineCall = false;
            currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
          }
        }
      }
      if (isCallOut && !isFromPusher) {
        playAudio("audios/ring-sound.mp3");
      }
    } else if (state.state == CallStateEnum.ENDED || state.state == CallStateEnum.FAILED) {
      if (Platform.isAndroid) {
        AppMethodChannel.instance.invokeMethod(MethodKey.stopService);
      }
      if (_timer != null) _timer!.cancel();
      await disableFlagIncoming();
      assetsAudioPlayer.stop();

      if (isFromPusher || isLaunchedApp) {
        await CallKeep.instance.endAllCalls();
        if (Platform.isIOS && state.state == CallStateEnum.FAILED && !isEndCallFromSocket) {
          await AppMethodChannel.instance.invokeMethod(MethodKey.missedCall);
        }
        SipCubit.instance.helper.unregister(true);
        print("START UNREG");
      }
      if (state.state == CallStateEnum.FAILED) {
        emit(AppCallingState(AppCallingStateEnum.failed));
      } else {
        emit(AppCallingState(AppCallingStateEnum.end));
        print('END CALL in Cubit');
      }
    } else if (state.state == CallStateEnum.ACCEPTED) {
      startTimer();
      print("startTimer CALLED");
      emit(TimerSate("Connecting..."));
      emit(AppCallingState(AppCallingStateEnum.answer));
      assetsAudioPlayer.stop();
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
  void registrationStateChanged(RegistrationState state) async {
    print('onRegister State ::: ${state}');
    // TODO: implement registrationStateChanged
    if (state.state == RegistrationStateEnum.UNREGISTERED) {
      await disableFlagIncoming();
      if (isFromPusher) CallService.closeApp();
    }
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
  }

  Future<void> disableFlagIncoming() async {
    if (Platform.isAndroid) {
      await PreferenceUtils.setBool(PrefKey.isLaunchedApp, false);
      await PreferenceUtils.setBool(PrefKey.isIncomingFromFCM, false);
    } else {
      await AppMethodChannel.instance.invokeMethod(MethodKey.disableFlagIncoming);
    }
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countTime++;
      int m = countTime ~/ 60;
      int s = countTime % 60;
      String durationString = '${(m < 10) ? '0$m' : m}:${(s < 10) ? '0$s' : s}';
      notifyTimer(durationString);
      // if (!_timer!.isActive) return;
      // if (isDisposed) return;
      print("EMIT TIMER: $durationString");
      emit(TimerSate(durationString));
    });
  }
}
