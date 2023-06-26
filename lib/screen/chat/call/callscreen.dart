import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'widgets/action_button.dart';

class CallScreenWidget extends StatefulWidget {
  const CallScreenWidget({super.key});

  @override
  _MyCallScreenWidget createState() => _MyCallScreenWidget();
}

class _MyCallScreenWidget extends State<CallScreenWidget> {
  late DateTime startTime;
  late DateTime currentTime;
  Duration totalCallDuration = Duration.zero;

  final TextEditingController _myController = TextEditingController();
  late Timer timer = Timer(Duration.zero, () {});

  late Timer _timerDots;
  int _dotCount = 0;
  final ValueNotifier<String> _dotsNotifier = ValueNotifier<String>('');

  String? callRemote = 'Unknown';
  String timeText = '00:00';
  bool checkConfir = false;
  bool checkEnded = false;
  bool _showNumPad = false;

  bool checkMute = false;
  bool checkSpeaker = false;
  bool checkKeyboard = false;
  bool checkHold = true;

  @override
  void dispose() {
    timer.cancel();
    _stopTimer();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
    getCurrentCallRemote();
  }

  void _startTimer() {
    _timerDots = Timer.periodic(Duration(milliseconds: 500), (timer) {
      setState(() {
        _dotCount = (_dotCount + 1) % 4;
        _dotsNotifier.value = '.' * _dotCount;
      });
    });
  }

  void _stopTimer() {
    _timerDots.cancel();
  }

  void getCurrentCallRemote() {
    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        setState(() {
          check = event.state.toString();
        });
        print('MifoneSdkFlutter.instance.setEventListener ===================\n');
        print(check);
        if (check == 'CallStateEnum.PROGRESS') {
          setState(() {
            callRemote = MifoneSdkFlutter.instance.getRemoteIdentity();
          });
        }
      },
    );
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void _handleDtmf(String tone) {
    MifoneSdkFlutter.instance.handleCallDtmf(tone);
  }

  void _handleKeyPad() {
    setState(() {
      _showNumPad = !_showNumPad;
    });
  }

  List<Widget> _buildNumPad() {
    var lables = [
      [
        {'1': ''},
        {'2': 'abc'},
        {'3': 'def'}
      ],
      [
        {'4': 'ghi'},
        {'5': 'jkl'},
        {'6': 'mno'}
      ],
      [
        {'7': 'pqrs'},
        {'8': 'tuv'},
        {'9': 'wxyz'}
      ],
      [
        {'*': ''},
        {'0': '+'},
        {'#': ''}
      ],
    ];

    return lables
        .map((row) => Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row
                    .map((label) => ActionButton(
                          title: label.keys.first,
                          subTitle: label.values.first,
                          onPressed: () => _handleDtmf(label.keys.first),
                          number: true,
                        ))
                    .toList())))
        .toList();
  }

  String callId = '';
  var check = '';
  checkConfirm() {
    MifoneSdkFlutter.instance.getRegistrationState();

    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        setState(() {
          check = event.state.toString();
        });
        print(check);
        if (check == 'CallStateEnum.CONFIRMED') {
          // bắt máy
          setState(() {
            checkConfir = true;
            startTime = DateTime.now();
            timer = Timer.periodic(const Duration(seconds: 1), (timer) {
              setState(() {
                currentTime = DateTime.now();
                Duration timeElapsed = currentTime.difference(startTime);
                timeText = formatTime(timeElapsed);
                totalCallDuration = Duration.zero;
              });
            });
          });
          callId = MifoneSdkFlutter.instance.getCallId();
        } else if (check == 'CallStateEnum.ENDED' ||
            check == 'CallStateEnum.FAILED') {
          Navigator.pop(context);
          setState(() {
            totalCallDuration += currentTime.difference(startTime);
            checkEnded = true;
            if (checkEnded) {
              print(
                  'Tổng thời gian cuộc gọi: ${formatTime(totalCallDuration)}');
            }
          });
        }
        print(
            '----------------------------------- [TEST] ------------------------------------------');
        print(event.state.toString());
      },
    );
  }

  String formatTime(Duration duration) {
    String twoDigits(int n) {
      if (n >= 10) return "$n";
      return "0$n";
    }

    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    checkConfirm();
    Size sizeScreen = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xff202023),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              SizedBox(
                height: sizeScreen.height * 0.1,
              ),
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  color: const Color(0xff5AB873),
                ),
                child: const Center(
                    child: Text(
                  'M',
                  style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600),
                )),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                callRemote ?? 'Unknown',
                style: const TextStyle(color: Colors.white, fontSize: 25),
              ),
              const SizedBox(
                height: 10,
              ),
              // Text(
              //   checkConfir ? timeText : 'Calling...',
              //   style: const TextStyle(color: Colors.white, fontSize: 20),
              // ),
              //  AnimatedBuilder(
              //   animation: _dotsNotifier,
              //   builder: (context, child) {
              //     print('===============');
              //     print(_dotsNotifier);
              //     return Text(
              //       'Calling$_dotsNotifier',
              //       style: TextStyle(fontSize: 24),
              //     );
              //   },
              // )
              ValueListenableBuilder<String>(
                valueListenable: _dotsNotifier,
                builder: (context, value, child) {
                  return Text(
                    checkConfir ? timeText : 'Calling$value',
                    style: const TextStyle(fontSize: 20, color: Colors.white,),
                  );
                },
              )
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  optionCall(
                      icon: Icon(
                        checkMute ? Icons.mic_off_outlined : Icons.mic,
                        color: checkMute?  Colors.white : Colors.grey[350],
                      ),
                      onPressed: () {
                        MifoneSdkFlutter.instance.handleMute(checkMute);
                        setState(() {
                          checkMute = !checkMute;
                        });
                      },
                      text: 'Micro'),
                  const SizedBox(
                    height: 15,
                  ),
                  // optionCall(
                  //     icon: const Icon(
                  //       Icons.phone_forwarded_rounded,
                  //       color: Colors.white,
                  //     ),
                  //     onPressed: () {},
                  //     text: 'Add call'),
                ],
              ),
              Column(
                children: [
                  optionCall(
                      icon: const Icon(
                        Icons.keyboard_alt_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          checkKeyboard = true;
                          _showSimpleDialog();
                        });
                      },
                      text: 'Numpad'),
                  const SizedBox(
                    height: 15,
                  ),
                  // optionCall(
                  //     icon: Icon(
                  //       Icons.pause,
                  //       color: checkHold ? Colors.grey : Colors.white,
                  //     ),
                  //     onPressed: () {
                  //       setState(() {
                  //         checkHold = !checkHold;
                  //         print('checkHold========');
                  //         print(checkHold);
                  //       });

                  //       MifoneSdkFlutter.instance.hold(checkHold);
                  //     },
                  //     text: 'Hold'),
                ],
              ),
              Column(
                children: [
                  optionCall(
                      icon: Icon(
                        Icons.volume_up_outlined,
                        color: checkSpeaker ? Colors.white : Colors.grey[350],
                      ),
                      onPressed: () {
                        checkSpeaker = !checkSpeaker;
                        MifoneSdkFlutter.instance.handleSpeaker(checkSpeaker);
                        setState(() {
                          checkSpeaker = !checkSpeaker;
                        });
                      },
                      text: 'Speaker'),
                  const SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 30),
            child: Center(
              child: SizedBox(
                width: 60,
                height: 60,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                      MifoneSdkFlutter.instance.hangup();
                    },
                    icon: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                    ),
                    // Image.asset(
                    //   'assets/images/hangup_up_icon.png',
                    //   color: Colors.white,
                    // ),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget optionCall(
      {required Icon icon,
      required String text,
      required VoidCallback onPressed}) {
    return Column(
      children: [
        IconButton(
          onPressed: onPressed,
          icon: icon,
          iconSize: 35,
        ),
        const SizedBox(
          height: 5,
        ),
        Text(
          text,
          style: const TextStyle(color: Colors.white54),
        )
      ],
    );
  }

  Future<void> _showSimpleDialog() async {
    await showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return SimpleDialog(
            backgroundColor: Colors.transparent,
            children: _buildNumPad(),
          );
        });
  }
}


// import 'dart:async';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart';
// import 'package:midesk/accessories/style/HexColor.dart';
// import 'package:midesk/libs/sip_ua.dart';
// import 'package:midesk/screen/chat/call/call_failed.dart';
// import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
// import 'widgets/action_button.dart';

// class CallScreenWidget extends StatefulWidget {
//   const CallScreenWidget({Key? key}) : super(key: key);
//   @override
//   _MyCallScreenWidget createState() => _MyCallScreenWidget();
// }

// class _MyCallScreenWidget extends State<CallScreenWidget> {
//   RTCVideoRenderer? _localRenderer = RTCVideoRenderer();
//   RTCVideoRenderer? _remoteRenderer = RTCVideoRenderer();
//   double? _localVideoHeight;
//   double? _localVideoWidth;
//   EdgeInsetsGeometry? _localVideoMargin;
//   MediaStream? _localStream;
//   MediaStream? _remoteStream;

//   bool _showNumPad = false;
//   String _timeLabel = '00:00';
//   late Timer _timer;
//   bool _audioMuted = false;
//   bool _videoMuted = false;
//   bool _speakerOn = false;
//   bool _hold = false;
//   String? _holdOriginator;

//   bool get voiceonly =>
//       (_localStream == null || _localStream!.getVideoTracks().isEmpty) &&
//       (_remoteStream == null || _remoteStream!.getVideoTracks().isEmpty);

//   // String? get remote_identity => call!.remote_identity;

//   // String get direction => call!.direction;

//   //Call? get call => widget._call;

//   @override
//   initState() {
//     super.initState();
//     _initRenderers();
//     _startTimer();
//   }

//   initStateCall() {
//     MifoneSdkFlutter.instance.setEventListener((event) {
//       String checkState = event.state.toString();
//       switch (checkState) {
//         case 'CallStateEnum.STREAM':
//           //_handelStreams(checkState);
//           break;
//         case 'CallStateEnum.ENDED':
//           _backToBackDial();
//           break;
//         case 'CallStateEnum.FAILED':
//           _backToDialPad();
//           break;
//         case 'CallStateEnum.UNMUTED':
//         case 'CallStateEnum.MUTED':
//         case 'CallStateEnum.CONNECTING':
//         case 'CallStateEnum.PROGRESS':
//         case 'CallStateEnum.ACCEPTED':
//         case 'CallStateEnum.CONFIRMED':
//         case 'CallStateEnum.HOLD':
//         case 'CallStateEnum.UNHOLD':
//         case 'CallStateEnum.NONE':
//         case 'CallStateEnum.CALL_INITIATION':
//         case 'CallStateEnum.REFER':
//           break;
//       }
//     });
//   }

//   @override
//   deactivate() {
//     super.deactivate();
//     _disposeRenderers();
//   }

//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
//       Duration duration = Duration(seconds: timer.tick);
//       if (mounted) {
//         setState(() {
//           _timeLabel = [duration.inMinutes, duration.inSeconds]
//               .map((seg) => seg.remainder(60).toString().padLeft(2, '0'))
//               .join(':');
//         });
//       } else {
//         _timer.cancel();
//       }
//     });
//   }

//   void _initRenderers() async {
//     if (_localRenderer != null) {
//       await _localRenderer!.initialize();
//     }
//     if (_remoteRenderer != null) {
//       await _remoteRenderer!.initialize();
//     }
//   }

//   void _disposeRenderers() {
//     if (_localRenderer != null) {
//       _localRenderer!.dispose();
//       _localRenderer = null;
//     }
//     if (_remoteRenderer != null) {
//       _remoteRenderer!.dispose();
//       _remoteRenderer = null;
//     }
//   }

//   @override
//   void callStateChanged(Call call, CallState callState) {
//     // print('\n------------------------------------------------------\n');
//     // print('[TEST] callStateChanged: ${callState.state.toString()}');

//     // if (callState.state == CallStateEnum.HOLD ||
//     //     callState.state == CallStateEnum.UNHOLD) {
//     //   _hold = callState.state == CallStateEnum.HOLD;
//     //   _holdOriginator = callState.originator;
//     //   setState(() {});
//     //   return;
//     // }

//     // if (callState.state == CallStateEnum.MUTED) {
//     //   if (callState.audio!) _audioMuted = true;
//     //   if (callState.video!) _videoMuted = true;
//     //   setState(() {});
//     //   return;
//     // }

//     // if (callState.state == CallStateEnum.UNMUTED) {
//     //   if (callState.audio!) _audioMuted = false;
//     //   if (callState.video!) _videoMuted = false;
//     //   setState(() {});
//     //   return;
//     // }

//     // if (callState.state != CallStateEnum.STREAM) {
//     //   _state = callState.state;
//     // }

//     switch (callState.state) {
//       case CallStateEnum.STREAM:
//         _handelStreams(callState);
//         break;
//       case CallStateEnum.ENDED:
//         _backToBackDial();
//         break;
//       case CallStateEnum.FAILED:
//         _backToDialPad();
//         break;
//       case CallStateEnum.UNMUTED:
//       case CallStateEnum.MUTED:
//       case CallStateEnum.CONNECTING:
//       case CallStateEnum.PROGRESS:
//       case CallStateEnum.ACCEPTED:
//       case CallStateEnum.CONFIRMED:
//       case CallStateEnum.HOLD:
//       case CallStateEnum.UNHOLD:
//       case CallStateEnum.NONE:
//       case CallStateEnum.CALL_INITIATION:
//       case CallStateEnum.REFER:
//         break;
//     }
//   }

//   @override
//   void transportStateChanged(TransportState state) {}

//   @override
//   void registrationStateChanged(RegistrationState state) {}

//   void _cleanUp() {
//     _localStream?.getTracks().forEach((track) {
//       track.stop();
//     });
//     _localStream!.dispose();
//     _localStream = null;
//   }

//   void _backToDialPad() {
//     _timer.cancel();
//     Timer(const Duration(seconds: 2), () {
//       //Navigator.of(context).pop();
//       Navigator.push(
//         context,
//         CupertinoPageRoute(
//           builder: (context) => CallFailed(),
//         ),
//       );
//       //_buildWidgetOpps(context);
//     });
//     _cleanUp();
//   }

//   void _backToBackDial() {
//     _timer.cancel();
//     Timer(const Duration(seconds: 2), () {
//       Navigator.of(context).pop();
//     });
//     _cleanUp();
//   }

//   Widget _buildWidgetOpps(BuildContext context) {
//     return Stack(
//       fit: StackFit.expand,
//       children: [
//         Image.asset(
//           "assets/images/modern-call-center.png",
//           fit: BoxFit.cover,
//         ),
//         Positioned(
//           bottom: MediaQuery.of(context).size.height * 0.14,
//           left: MediaQuery.of(context).size.width * 0.065,
//           child: Container(
//             decoration: BoxDecoration(
//               boxShadow: [
//                 BoxShadow(
//                   offset: const Offset(0, 5),
//                   blurRadius: 25,
//                   color: Colors.black.withOpacity(0.17),
//                 ),
//               ],
//             ),
//             child: TextButton(
//               style: ButtonStyle(
//                   backgroundColor: MaterialStateProperty.all(Colors.red),
//                   shape: MaterialStateProperty.all<RoundedRectangleBorder>(
//                       RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(50.0),
//                           side: const BorderSide(color: Colors.red)))),
//               onPressed: () {},
//               child: Text("Back".toUpperCase()),
//             ),
//           ),
//         )
//       ],
//     );
//   }

//   void _handelStreams(CallState event) async {
//     // MediaStream? stream = event.stream;
//     // if (event.originator == 'local') {
//     //   if (_localRenderer != null) {
//     //     _localRenderer!.srcObject = stream;
//     //   }
//     //   if (!kIsWeb && !WebRTC.platformIsDesktop) {
//     //     event.stream?.getAudioTracks().first.enableSpeakerphone(false);
//     //   }
//     //   _localStream = stream;
//     // }
//     // if (event.originator == 'remote') {
//     //   if (_remoteRenderer != null) {
//     //     _remoteRenderer!.srcObject = stream;
//     //   }
//     //   _remoteStream = stream;
//     // }

//     // setState(() {
//     //   _resizeLocalVideo();
//     // });
//   }

//   void _handleHangup() {
//     MifoneSdkFlutter.instance.hangup();
//     _timer.cancel();
//   }

//   void _handleAccept() async {
//     // bool remoteHasVideo = call!.remote_has_video;
//     // final mediaConstraints = <String, dynamic>{
//     //   'audio': true,
//     //   'video': remoteHasVideo
//     // };
//     // MediaStream mediaStream;

//     // if (kIsWeb && remoteHasVideo) {
//     //   mediaStream =
//     //       await navigator.mediaDevices.getDisplayMedia(mediaConstraints);
//     //   mediaConstraints['video'] = false;
//     //   MediaStream userStream =
//     //       await navigator.mediaDevices.getUserMedia(mediaConstraints);
//     //   mediaStream.addTrack(userStream.getAudioTracks()[0], addToNative: true);
//     // } else {
//     //   mediaConstraints['video'] = remoteHasVideo;
//     //   mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
//     // }

//     // call!.answer(helper!.buildCallOptions(false),
//     //     mediaStream: mediaStream);
//   }

//   void _switchCamera() {
//     if (_localStream != null) {
//       Helper.switchCamera(_localStream!.getVideoTracks()[0]);
//     }
//   }

//   void _muteAudio() {
//     MifoneSdkFlutter.instance.handleMute(_audioMuted);
//   }

//   void _handleHold() {}

//   late String _tansfer_target;
//   void _handleTransfer() {
//     showDialog<Null>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Enter target to transfer.'),
//           content: TextField(
//             onChanged: (String text) {
//               setState(() {
//                 _tansfer_target = text;
//               });
//             },
//             decoration: const InputDecoration(
//               hintText: 'URI or Username',
//             ),
//             textAlign: TextAlign.center,
//           ),
//           actions: <Widget>[
//             TextButton(
//               child: const Text('Ok'),
//               onPressed: () {
//                 ///call!.refer(_tansfer_target);
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: const Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

  // void _handleDtmf(String tone) {
  //   MifoneSdkFlutter.instance.handleCallDtmf(tone);
  // }

  // void _handleKeyPad() {
  //   setState(() {
  //     _showNumPad = !_showNumPad;
  //   });
  // }

//   void _toggleSpeaker() {
//     _speakerOn = !_speakerOn;
//     MifoneSdkFlutter.instance.handleSpeaker(_speakerOn);
//   }

  // List<Widget> _buildNumPad() {
  //   var lables = [
  //     [
  //       {'1': ''},
  //       {'2': 'abc'},
  //       {'3': 'def'}
  //     ],
  //     [
  //       {'4': 'ghi'},
  //       {'5': 'jkl'},
  //       {'6': 'mno'}
  //     ],
  //     [
  //       {'7': 'pqrs'},
  //       {'8': 'tuv'},
  //       {'9': 'wxyz'}
  //     ],
  //     [
  //       {'*': ''},
  //       {'0': '+'},
  //       {'#': ''}
  //     ],
  //   ];

  //   return lables
  //       .map((row) => Padding(
  //           padding: const EdgeInsets.all(3),
  //           child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //               children: row
  //                   .map((label) => ActionButton(
  //                         title: label.keys.first,
  //                         subTitle: label.values.first,
  //                         onPressed: () => _handleDtmf(label.keys.first),
  //                         number: true,
  //                       ))
  //                   .toList())))
  //       .toList();
  // }

//   Widget _buildActionButtons() {
//     var hangupBtn = ActionButton(
//       title: "hangup",
//       onPressed: () => _handleHangup(),
//       icon: Icons.call_end,
//       fillColor: Colors.red,
//     );

//     var hangupBtnInactive = ActionButton(
//       title: "hangup",
//       onPressed: () {},
//       icon: Icons.call_end,
//       fillColor: Colors.grey,
//     );

//     var basicActions = <Widget>[];
//     var advanceActions = <Widget>[];

//     MifoneSdkFlutter.instance.setEventListener((event) {
//       String check = event.state.toString();
//       String direction = MifoneSdkFlutter.instance.callDirect();
//       switch (check) {
//         case 'CallStateEnum.NONE':
//         case 'CallStateEnum.CONNECTING':
//           // if (direction == 'INCOMING') {
//           //   basicActions.add(ActionButton(
//           //     title: "Accept",
//           //     fillColor: Colors.green,
//           //     icon: Icons.phone,
//           //     onPressed: () => _handleAccept(),
//           //   ));
//           //   basicActions.add(hangupBtn);
//           // } else {
//           //   basicActions.add(hangupBtn);
//           // }
//           basicActions.add(hangupBtn);
//           break;
//         case 'CallStateEnum.ACCEPTED':
//         case 'CallStateEnum.CONFIRMED':
//           {
//             advanceActions.add(ActionButton(
//               title: _audioMuted ? 'unmute' : 'mute',
//               icon: _audioMuted ? Icons.mic_off : Icons.mic,
//               checked: _audioMuted,
//               onPressed: () => _muteAudio(),
//             ));

//             advanceActions.add(ActionButton(
//               title: "keypad",
//               icon: Icons.dialpad,
//               onPressed: () => _handleKeyPad(),
//             ));

//             // if (voiceonly) {
//             //   advanceActions.add(ActionButton(
//             //     title: "keypad",
//             //     icon: Icons.dialpad,
//             //     onPressed: () => _handleKeyPad(),
//             //   ));
//             // }
//             //  else {
//             //   advanceActions.add(ActionButton(
//             //     title: "switch camera",
//             //     icon: Icons.switch_video,
//             //     onPressed: () => _switchCamera(),
//             //   ));
//             // }

//             // if (voiceonly) {
//             //   advanceActions.add(ActionButton(
//             //     title: _speakerOn ? 'speaker off' : 'speaker on',
//             //     icon: _speakerOn ? Icons.volume_off : Icons.volume_up,
//             //     checked: _speakerOn,
//             //     onPressed: () => _toggleSpeaker(),
//             //   ));
//             // }

//             advanceActions.add(ActionButton(
//               title: _speakerOn ? 'speaker off' : 'speaker on',
//               icon: _speakerOn ? Icons.volume_off : Icons.volume_up,
//               checked: _speakerOn,
//               onPressed: () => _toggleSpeaker(),
//             ));

//             // basicActions.add(ActionButton(
//             //   title: _hold ? 'unhold' : 'hold',
//             //   icon: _hold ? Icons.play_arrow : Icons.pause,
//             //   checked: _hold,
//             //   onPressed: () => _handleHold(),
//             // ));

//             basicActions.add(hangupBtn);

//             // if (_showNumPad) {
//             //   basicActions.add(ActionButton(
//             //     title: "back",
//             //     icon: Icons.keyboard_arrow_down,
//             //     onPressed: () => _handleKeyPad(),
//             //   ));
//             // } else {
//             //   basicActions.add(ActionButton(
//             //     title: "transfer",
//             //     icon: Icons.phone_forwarded,
//             //     onPressed: () => _handleTransfer(),
//             //   ));
//             // }
//           }
//           break;
//         case 'CallStateEnum.FAILED':
//         case 'CallStateEnum.ENDED':
//           basicActions.add(hangupBtnInactive);
//           break;
//         case 'CallStateEnum.PROGRESS':
//           advanceActions.add(ActionButton(
//             title: _audioMuted ? 'unmute' : 'mute',
//             icon: _audioMuted ? Icons.mic_off : Icons.mic,
//             checked: _audioMuted,
//             onPressed: () => _muteAudio(),
//           ));

//           advanceActions.add(ActionButton(
//             title: _speakerOn ? 'speaker off' : 'speaker on',
//             icon: _speakerOn ? Icons.volume_off : Icons.volume_up,
//             checked: _speakerOn,
//             onPressed: () => _toggleSpeaker(),
//           ));

//           basicActions.add(hangupBtn);
//           break;
//         default:
//           break;
//       }
//     });

//     var actionWidgets = <Widget>[];

//     if (_showNumPad) {
//       actionWidgets.addAll(_buildNumPad());
//     } else {
//       if (advanceActions.isNotEmpty) {
//         actionWidgets.add(Padding(
//             padding: const EdgeInsets.all(3),
//             child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: advanceActions)));
//       }
//     }

//     actionWidgets.add(Padding(
//         padding: const EdgeInsets.all(3),
//         child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: basicActions)));

//     return Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: actionWidgets);
//   }

//   Widget _buildContent() {
//     var stackWidgets = <Widget>[];

//     stackWidgets.add(Container(
//       alignment: Alignment.topRight,
//       child: AnimatedContainer(
//         // ignore: sort_child_properties_last
//         child: RTCVideoView(_localRenderer!),
//         height: _localVideoHeight,
//         width: _localVideoWidth,
//         alignment: Alignment.topRight,
//         duration: const Duration(milliseconds: 300),
//         margin: _localVideoMargin,
//       ),
//     ));

//     stackWidgets.addAll([
//       Positioned(
//         top: voiceonly ? 80 : 30,
//         left: 0,
//         right: 0,
//         child: Center(
//             child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             Center(
//                 child: Padding(
//               padding: const EdgeInsets.all(6),
//               child:
//                   // Text(
//                   //   'JAMES',
//                   //   style: TextStyle(
//                   //       fontSize: 32,
//                   //       color: Colors.white,
//                   //       fontWeight: FontWeight.w600),
//                   // )
//                   Container(
//                 height: 70,
//                 width: 70,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(50),
//                   color: const Color(0xff5AB873),
//                 ),
//                 child: const Center(
//                     child: Text(
//                   'P',
//                   style: TextStyle(fontSize: 20, color: Colors.black),
//                 )),
//               ),
//             )),
//             Center(
//                 child: Padding(
//                     padding: const EdgeInsets.all(6),
//                     child: Text(
//                       MifoneSdkFlutter.instance.getRemoteIdentity(),
//                       style: const TextStyle(fontSize: 18, color: Colors.white),
//                     ))),
//             Center(
//                 child: Padding(
//                     padding: const EdgeInsets.all(6),
//                     child: Text(_timeLabel,
//                         style: const TextStyle(
//                             fontSize: 14, color: Colors.white))))
//           ],
//         )),
//       ),
//     ]);

//     return Stack(
//       children: stackWidgets,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         body: Container(
//           color: kAppBar,
//           child: _buildContent(),
//         ),
//         floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//         floatingActionButton: Padding(
//             padding: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 24.0),
//             child: SizedBox(width: 320, child: _buildActionButtons())));
//   }
// }
