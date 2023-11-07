import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
import 'package:midesk/screen/chat/call/widgets/animation_pulse.dart';
import 'package:midesk/screen/chat/call/widgets/calling_dots.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/preference_utils.dart';

import 'widgets/action_button.dart';

// main ==> call_screen
// init call with incoming
// if accept call ==> make call with call already

class CallScreenWidget extends StatefulWidget {
  final MiFoneHelper? _helper;
  final Call? _call;
  String typeCall;

  CallScreenWidget(this._helper, this._call, this.typeCall, {Key? key})
      : super(key: key);

  @override
  State<CallScreenWidget> createState() => _MyCallScreenWidget();
}

class _MyCallScreenWidget extends State<CallScreenWidget>
    implements MiFoneHelperListener {
  RTCVideoRenderer? _localRenderer = RTCVideoRenderer();
  RTCVideoRenderer? _remoteRenderer = RTCVideoRenderer();
  double? _localVideoHeight;
  double? _localVideoWidth;
  EdgeInsetsGeometry? _localVideoMargin;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  bool _showNumPad = false;
  String _timeLabel = '00:00';

  String _currentState = "calling";

  bool _audioMuted = false;
  bool _videoMuted = false;
  bool _speakerOn = false;
  bool _hold = false;
  bool _mirror = true;
  bool checkKeyboard = false;
  String? _holdOriginator;
  CallStateEnum _state = CallStateEnum.NONE;

  bool isIncomingCall = false;

  late String _transferTarget;
  Timer _timer = Timer(const Duration(milliseconds: 1), () {});

  MiFoneHelper? get helper => widget._helper;

  bool get voiceOnly =>
      (_localStream == null || _localStream!.getVideoTracks().isEmpty) &&
      (_remoteStream == null || _remoteStream!.getVideoTracks().isEmpty);

  String? get remoteIdentity => call!.remote_identity;

  String get direction => call!.direction;

  Call? get call => widget._call;

  bool isInCall = false;
  bool isCallActive = true;

  @override
  initState() {
    super.initState();
    _initRenderers();
    helper!.addMiFoneHelperListener(this);
    _currentState = widget.typeCall;
  }

  @override
  deactivate() {
    super.deactivate();
    helper!.removeMiFoneHelperListener(this);
    _disposeRenderers();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      Duration duration = Duration(seconds: timer.tick);
      if (mounted) {
        setState(() {
          _timeLabel = [duration.inMinutes, duration.inSeconds]
              .map((seg) => seg.remainder(60).toString().padLeft(2, '0'))
              .join(':');
        });
      } else {
        _timer.cancel();
      }
    });
  }

  void _initRenderers() async {
    if (_localRenderer != null) {
      await _localRenderer!.initialize();
    }
    if (_remoteRenderer != null) {
      await _remoteRenderer!.initialize();
    }
  }

  void _disposeRenderers() {
    if (_localRenderer != null) {
      _localRenderer!.dispose();
      _localRenderer = null;
    }
    if (_remoteRenderer != null) {
      _remoteRenderer!.dispose();
      _remoteRenderer = null;
    }
  }

  @override
  void callStateChanged(Call call, CallState callState) {
    print("CHECK CALL STATE:   ${direction.toString()}");
    print("CHECK CALL STATE:   ${callState.state.toString()}");
    if (callState.state == CallStateEnum.HOLD ||
        callState.state == CallStateEnum.UNHOLD) {
      _hold = callState.state == CallStateEnum.HOLD;
      _holdOriginator = callState.originator;
      setState(() {});
      return;
    }

    if (callState.state == CallStateEnum.MUTED) {
      if (callState.audio!) _audioMuted = true;
      if (callState.video!) _videoMuted = true;
      setState(() {});
      return;
    }

    if (callState.state == CallStateEnum.UNMUTED) {
      if (callState.audio!) _audioMuted = false;
      if (callState.video!) _videoMuted = false;
      setState(() {});
      return;
    }

    if (callState.state != CallStateEnum.STREAM) {
      _state = callState.state;
    }

    switch (callState.state) {
      case CallStateEnum.STREAM:
        _handelStreams(callState);
        break;
      case CallStateEnum.ENDED:
      case CallStateEnum.FAILED:
        _backToDialPad();
        break;
      case CallStateEnum.UNMUTED:
      case CallStateEnum.MUTED:
      case CallStateEnum.CONNECTING:
      case CallStateEnum.PROGRESS:
      case CallStateEnum.ACCEPTED:
        if (direction == 'OUTGOING') {
          print('CHECK Đợi');
        }
      case CallStateEnum.CONFIRMED:
        setState(() {
          _currentState = 'start_timer';
        });
        _startTimer();
        break;
      case CallStateEnum.HOLD:
      case CallStateEnum.UNHOLD:
      case CallStateEnum.NONE:
      case CallStateEnum.CALL_INITIATION:
      case CallStateEnum.REFER:
        break;
    }
  }

  @override
  void transportStateChanged(TransportState state) {}

  @override
  void registrationStateChanged(RegistrationState state) {}

  void _cleanUp() {
    if (_localStream == null) return;
    _localStream?.getTracks().forEach((track) {
      track.stop();
    });
    _localStream!.dispose();
    _localStream = null;
  }

  void _backToDialPad() {
    try {
      if (_timer.isActive) {
        _timer.cancel();
      }

      Timer(const Duration(seconds: 1), () {
        Navigator.of(context).pop();
      });
      _cleanUp();
    } catch (e) {
      print("Erorr: ${e.toString()}");
    }
  }

  void _handelStreams(CallState event) async {
    MediaStream? stream = event.stream;
    if (event.originator == 'local') {
      if (_localRenderer != null) {
        _localRenderer!.srcObject = stream;
      }
      if (!kIsWeb && !WebRTC.platformIsDesktop) {
        event.stream?.getAudioTracks().first.enableSpeakerphone(false);
      }
      _localStream = stream;
    }
    if (event.originator == 'remote') {
      if (_remoteRenderer != null) {
        _remoteRenderer!.srcObject = stream;
      }
      _remoteStream = stream;
    }

    setState(() {
      _resizeLocalVideo();
    });
  }

  void _resizeLocalVideo() {
    _localVideoMargin = _remoteStream != null
        ? const EdgeInsets.only(top: 15, right: 15)
        : const EdgeInsets.all(0);
    _localVideoWidth = _remoteStream != null
        ? MediaQuery.of(context).size.width / 4
        : MediaQuery.of(context).size.width;
    _localVideoHeight = _remoteStream != null
        ? MediaQuery.of(context).size.height / 4
        : MediaQuery.of(context).size.height;
  }

  void _handleHangup() {
    try {
      call!.hangup({'status_code': 603});
      MifoneService.instance.setIncomingFlag(false);
      CallService().endAllCalls();
      if (_timer.isActive) {
        _timer.cancel();
      }
    } catch (e) {
      print("Eror: ${e.toString()}");
    }
  }

  void _handleAccept() async {
    bool remoteHasVideo = call!.remote_has_video;
    final mediaConstraints = <String, dynamic>{
      'audio': true,
      'video': remoteHasVideo
    };
    MediaStream mediaStream;

    if (kIsWeb && remoteHasVideo) {
      mediaStream =
          await navigator.mediaDevices.getDisplayMedia(mediaConstraints);
      mediaConstraints['video'] = false;
      MediaStream userStream =
          await navigator.mediaDevices.getUserMedia(mediaConstraints);
      mediaStream.addTrack(userStream.getAudioTracks()[0], addToNative: true);
    } else {
      mediaConstraints['video'] = remoteHasVideo;
      mediaStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    }

    call!.answer(helper!.buildCallOptions(!remoteHasVideo),
        mediaStream: mediaStream);
  }

  void _switchCamera() {
    if (_localStream != null) {
      Helper.switchCamera(_localStream!.getVideoTracks()[0]);
      setState(() {
        _mirror = !_mirror;
      });
    }
  }

  void _muteAudio() {
    if (_audioMuted) {
      call!.unmute(true, false);
    } else {
      call!.mute(true, false);
    }
  }

  void _muteVideo() {
    if (_videoMuted) {
      call!.unmute(false, true);
    } else {
      call!.mute(false, true);
    }
  }

  void _handleHold() {
    if (_hold) {
      call!.unhold();
    } else {
      call!.hold();
    }
  }

  void _handleTransfer() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter target to transfer.'),
          content: TextField(
            onChanged: (String text) {
              setState(() {
                _transferTarget = text;
              });
            },
            decoration: const InputDecoration(
              hintText: 'URI or Username',
            ),
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Ok'),
              onPressed: () {
                call!.refer(_transferTarget);
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _handleDtmf(String tone) {
    print('Dtmf tone => $tone');
    call!.sendDTMF(tone);
  }

  void _handleKeyPad() {
    // setState(() {
    //   _showNumPad = !_showNumPad;
    // });

    setState(() {
      checkKeyboard = true;
      _showSimpleDialog();
    });
  }

  void _toggleSpeaker() {
    if (_localStream != null) {
      _speakerOn = !_speakerOn;
      if (!kIsWeb) {
        _localStream!.getAudioTracks()[0].enableSpeakerphone(_speakerOn);
      }
    }
  }

  // List<Widget> _buildNumPad() {
  //   final labels = [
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

  //   return labels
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

  List<Widget> _buildNumPad() {
    TextEditingController _numberController = TextEditingController();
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

    return [
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: _numberController,
          textAlign: TextAlign.center,
          readOnly: true,
          style: const TextStyle(fontSize: 20, color: Colors.white),
        ),
      ),
      ...lables
          .map(
            (row) => Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row
                    .map(
                      (label) => ActionButton(
                        title: label.keys.first,
                        subTitle: label.values.first,
                        onPressed: () => {
                          print("[ACTION NUMPAD]  ${label.keys.first}"),
                          _numberController.text += label.keys.first,
                          _handleDtmf(label.keys.first)
                        },
                        number: true,
                      ),
                    )
                    .toList(),
              ),
            ),
          )
          .toList(),
    ];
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

  Widget _buildActionButtons() {
    final hangupBtn = CircleIconButton(
      icon: Icons.call_end,
      color: Colors.red,
      onPressed: () {
        _handleHangup();
      },
    );

    final hangBtnConfirm = Ink(
      decoration: const ShapeDecoration(
        color: Colors.red,
        shape: CircleBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: IconButton(
          icon: const Icon(
            Icons.call_end,
            color: Colors.white,
            size: 25,
          ),
          onPressed: () {
            _handleHangup();
          },
        ),
      ),
    );

    final hangupBtnInactive = CircleIconButton(
      icon: Icons.call_end,
      color: Colors.red,
      onPressed: () {},
    );

    final basicActions = <Widget>[];
    final advanceActions = <Widget>[];

    switch (_state) {
      case CallStateEnum.NONE:
      case CallStateEnum.CONNECTING:
        if (direction == 'INCOMING') {
          basicActions.add(
            CircleIconButton(
              icon: Icons.call,
              color: Colors.green,
              onPressed: () {
                _handleAccept();
              },
            ),
          );
          basicActions.add(const SizedBox(
            width: 20,
          ));
          basicActions.add(hangupBtn);
        } else {
          basicActions.add(hangupBtn);
        }
        break;
      case CallStateEnum.ACCEPTED:
      case CallStateEnum.CONFIRMED:
        {
          isInCall = false;
          basicActions.add(hangBtnConfirm);
        }
        break;
      case CallStateEnum.FAILED:
      case CallStateEnum.ENDED:
        basicActions.add(hangupBtnInactive);
        break;
      case CallStateEnum.PROGRESS:
        basicActions.add(hangupBtn);
        break;
      default:
        print('Other state => $_state');
        break;
    }

    final actionWidgets = <Widget>[];

    if (_showNumPad) {
      actionWidgets.addAll(_buildNumPad());
    } else {
      if (advanceActions.isNotEmpty) {
        actionWidgets.add(
          Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: advanceActions),
          ),
        );
      }
    }

    actionWidgets.add(
      Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: basicActions),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: actionWidgets,
    );
  }

  Widget _buildOptionContent() {
    final stackWidgetsOption = <Widget>[];

    stackWidgetsOption.addAll([
      Container(
        padding: const EdgeInsets.only(top: 40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: _muteAudio,
                  highlightColor: Colors.grey,
                  borderRadius: BorderRadius.circular(50),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              color:
                                  _audioMuted ? Colors.white : Colors.blue[300],
                              borderRadius: BorderRadius.circular(100)),
                          child: Icon(
                              _audioMuted ? Icons.mic_off_outlined : Icons.mic,
                              color: _audioMuted ? Colors.black : Colors.white,
                              size: 30),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Mute',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14),
                ),
              ],
            ),
            Column(
              children: [
                InkWell(
                  onTap: _handleKeyPad,
                  highlightColor: Colors.grey,
                  borderRadius: BorderRadius.circular(50),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              color: Colors.blue[300],
                              borderRadius: BorderRadius.circular(100)),
                          child: const Icon(
                            Icons.keyboard_alt_outlined,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Numpad',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14),
                ),
              ],
            ),
            Column(
              children: [
                InkWell(
                  onTap: _toggleSpeaker,
                  highlightColor: Colors.grey,
                  borderRadius: BorderRadius.circular(50),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              color:
                                  _speakerOn ? Colors.white : Colors.blue[300],
                              borderRadius: BorderRadius.circular(100)),
                          child: Icon(
                              _speakerOn ? Icons.volume_up : Icons.volume_down,
                              color: _speakerOn ? Colors.black : Colors.white,
                              size: 30),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Speaker',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: stackWidgetsOption,
    );
  }

  Widget _buildContent() {
    final stackWidgets = <Widget>[];

    stackWidgets.addAll(
      [
        Positioned(
          top: voiceOnly ? 48 : 6,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 80,
                ),
                PulseAvatar(),
                Padding(
                  padding: const EdgeInsets.only(top: 30, bottom: 15),
                  child: Text(
                    '$remoteIdentity', // gọi đến hoặc nghe máy thì hiện số, call out thì ra calling
                    style: const TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_currentState == 'OUTGOING') ...[const CallingDots()],
                    if (_currentState == 'INCOMING') ...[
                      Text(
                        "Incoming Call",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade50,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                    if (_currentState == 'start_timer') ...[
                      Text(
                        _timeLabel,
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade50,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
                if (_currentState == 'INCOMING') ...[Container()],
                if (_currentState == 'calling') ...[
                  _buildOptionContent(),
                ],
                if (_currentState == 'start_timer') ...[
                  _buildOptionContent(),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    return Stack(
      children: stackWidgets,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.blue[300],
        body: Padding(
            padding: const EdgeInsets.only(top: 20), child: _buildContent()),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Container(
          width: 320,
          padding: const EdgeInsets.only(bottom: 10.0),
          child: _buildActionButtons(),
        ),
      ),
    );
  }

  @override
  void onNewMessage(MiFoneMessageRequest msg) {
    // NO OP
  }

  @override
  void onNewNotify(Notify ntf) {
    // NO OP
  }
}
