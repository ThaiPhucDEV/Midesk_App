import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/repositories/call_repository.dart';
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
    print("ADD LISTENER CALL CB");
    SipCubit.instance.helper.addMiFoneHelperListener(this);
  }
  static List<ObserveTimer> observers = [];
  Call? currCall;
  late String remoteTarget;
  bool isCallOut = false;
  bool isReactivePopup = false;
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
    bool backScreen = false,
    Call? currCall,
  }) async {
    this.isFromPusher = isFromPusher;
    this.isCallOut = isCallOut;
    this.remoteTarget = remoteTarget;
    this.currCall = currCall;

    if (!isFromPusher) {
      emit(AppCallingState(isCallOut
          ? AppCallingStateEnum.callOut
          : AppCallingStateEnum.incoming));
    }
    if (backScreen) {
      // emit(TimerSate(durationString));
      emit(AppCallingState(AppCallingStateEnum.answer));
      return;
    }

    countTime = 0;
    isHold = false;
    isMute = false;
    isEnableSpeaker = false;
    isAnswerCall = false;
    isDeclineCall = false;
    isEndCallFromSocket = false;
    bool isFirstEndCallFromSocket = true;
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
      if (remoteTarget.length < 10) {
        playAudio("audios/ring-sound.mp3");
      }
    }
    if (Platform.isAndroid) {
      AppMethodChannel.instance.invokeMethod(MethodKey.startService);
    }
    if (isFromPusher) {
      if (Platform.isIOS) {
        String url = CallRepository.instance.pusherHttpProvider.url;
        IO.Socket socket = IO.io(
          url,
          IO.OptionBuilder()
              .setTransports(['websocket'])
              .disableAutoConnect()
              .build(),
        );
        socket.connect();
        socket.onConnect((_) {
          print("DA KET NOI SOCKET-------->>");
          SipInfo sipInfo = DecryptionUtil.getSipInfo()!;
          String token = PreferenceUtils.getString(PrefKey.fcmToken) ?? '';
          socket.on('addedRoom', (data) {
            print("DA addedRoom SOCKET-------->>");
          });
          socket.on('endCall', (data) async {
            print("SOCKET ENDCALLLLLLL-------->>");
            isAnsweredCall = data['isAnswered'] == true;
            isEndCallFromSocket = true;
            if (!isAnsweredCall) {
              await AppMethodChannel.instance
                  .invokeMethod(MethodKey.missedCall);
            }
            if (isFirstEndCallFromSocket) {
              isFirstEndCallFromSocket = false;
            } else {
              return;
            }
            if (SipCubit.instance.helper.registered ||
                SipCubit.instance.helper.connecting) {
              SipCubit.instance.helper.unregister(true);
            } else {
              print("Socket exit app");
              CallService.closeApp();
            }
          });
          socket.emit(
              'initRoom', {'exten': sipInfo.extension, 'fcmToken': token});
          print("DA initRoom SOCKET-------->>");
        });
        bool isActive = await CallRepository.instance
            .checkActiveCall(PreferenceUtils.getString(PrefKey.callId) ?? "");
        if (!isActive) {
          await CallService.closeApp();
          return;
        }
        CallKeep.instance.onEvent.listen((event) async {
          print("IOS CK: ${event?.type}");
          if (event == null) return;
          switch (event.type) {
            case CallKeepEventType.callAccept:
              bool isOk = await CallRepository.instance.pushEndCallRemain(
                  PreferenceUtils.getString(PrefKey.callId) ?? "");
              if (!isOk) {
                await CallService.closeApp();
                return;
              }
              if (isEndCallFromSocket) return;
              CallService.registerSip(helper: SipCubit.instance.helper);
              if (this.currCall != null) {
                CallService.handleAcceptCall(call: this.currCall!);
              }
              isAnswerCall = true;
              break;
            case CallKeepEventType.callDecline:
              if (isEndCallFromSocket) return;
              bool isOk = await CallRepository.instance.pushEndCallRemain(
                  PreferenceUtils.getString(PrefKey.callId) ?? "");
              if (!isOk) {
                await CallService.closeApp();
                return;
              }
              CallService.registerSip(helper: SipCubit.instance.helper);
              if (isEndCallFromSocket) {
                CallService.disableFlagIncoming();
                SipCubit.instance.helper.unregister();
                return;
              }
              if (this.currCall != null) {
                this
                    .currCall!
                    .hangup({"cause": Causes.BUSY, "status_code": 486});
              } else {
                isDeclineCall = true;
              }
              break;
            case CallKeepEventType.callEnded:
              print('EVENT CALL KEEP');
              this.currCall!.hangup({'status_code': 603});
              break;
            case CallKeepEventType.callTimedOut:
              CallService.disableFlagIncoming();
              SipCubit.instance.helper.unregister(true);
              break;
            default:
              break;
          }
        });
      } else {
        bool isOk = await CallRepository.instance
            .pushEndCallRemain(PreferenceUtils.getString(PrefKey.callId) ?? '');
        if (!isOk) {
          CallService.closeApp();
          return;
        }
        CallService.registerSip(helper: SipCubit.instance.helper);
      }
      Duration timeOut;
      timeOut = const Duration(seconds: timeOutCall);
      timerTimeOut = Timer.periodic(timeOut, (timer) async {
        isTimeOut = true;
        if (this.currCall == null) {
          print("currCall BI NULLLL ->>>>>>>>>>>>");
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
        if (remoteTarget.length < 10) {
          playAudio("audios/incoming-sound.mp3");
        }
      }
    }
  }

  @override
  Future<void> close() {
    print("DA DONG CUBIT");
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
    CallService.disableFlagIncoming();
    if (currCall != null) {
      currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
      print("declineCall hangup ::");
    }
  }

  void cancelCall() async {
    print("cancelCall ::");
    CallService.disableFlagIncoming();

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
    print("Call Cubit: callStateChanged: ${state.state}, ${currCall == null}");
    currCall = call;
    if (state.state == CallStateEnum.PROGRESS) {
      if (isFromPusher) {
        if (Platform.isAndroid) {
          CallService.handleAcceptCall(
              call: currCall!, isEnableSpeaker: isEnableSpeaker);
        } else {
          if (isAnswerCall) {
            CallService.handleAcceptCall(
                call: currCall!, isEnableSpeaker: isEnableSpeaker);
          }
          if (isDeclineCall) {
            isDeclineCall = false;
            currCall!.hangup({"cause": Causes.BUSY, "status_code": 486});
          }
        }
      }
    } else if (state.state == CallStateEnum.ENDED ||
        state.state == CallStateEnum.FAILED) {
      if (Platform.isAndroid) {
        AppMethodChannel.instance.invokeMethod(MethodKey.stopService);
      }
      if (_timer != null) _timer!.cancel();
      CallService.disableFlagIncoming();
      assetsAudioPlayer.stop();

      if (isFromPusher) {
        await CallKeep.instance.endAllCalls();
        if (Platform.isIOS &&
            state.state == CallStateEnum.FAILED &&
            !isEndCallFromSocket) {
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
        _localStream =
            await navigator.mediaDevices.getUserMedia(mediaConstraints);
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
      CallService.disableFlagIncoming();
      if (isFromPusher) CallService.closeApp();
    }
  }

  @override
  void transportStateChanged(TransportState state) {
    // TODO: implement transportStateChanged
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
      print("EMIT TIMER: $durationString ${currCall == null}");
      emit(TimerSate(durationString));
    });
  }
}
