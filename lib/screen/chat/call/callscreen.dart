// ignore_for_file: must_be_immutable, no_leading_underscores_for_local_identifiers, unused_element, library_private_types_in_public_api

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/context_service.dart';
import 'package:midesk/theme/toast.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'widgets/action_button.dart';

enum CallStateEnum {
  CALL_INITIATION,
  CONNECTING,
  STREAM,
  PROGRESS,
  FAILED,
  CONFIRMED,
  ENDED,
}

class CallScreenWidget extends StatefulWidget {
  CallScreenWidget(this.remoteCall, {super.key});
  String remoteCall;

  @override
  _MyCallScreenWidget createState() => _MyCallScreenWidget();
}

class _MyCallScreenWidget extends State<CallScreenWidget> {
  late DateTime startTime;
  late DateTime currentTime;
  Duration totalCallDuration = Duration.zero;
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
  bool checkSpeaker = true;
  bool checkKeyboard = false;
  bool checkHold = true;
  bool _speakerOn = false;

  bool isCheckEnableButton = false;

  CallStateEnum lastStreamState = CallStateEnum.CALL_INITIATION;
  bool hasLastStreamState = false;

  @override
  void dispose() {
    MifoneSdkFlutter.instance.removeHelperListen();
    MifoneSdkFlutter.instance.clean();
    timer.cancel();
    _stopTimer();
    super.dispose();
  }

  @override
  deactivate() {
    super.deactivate();
    MifoneSdkFlutter.instance.removeHelperListen();
    MifoneSdkFlutter.instance.clean();
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
    getCurrentCallRemote();
  }

  void _startTimer() {
    _timerDots = Timer.periodic(const Duration(milliseconds: 500), (timer) {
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
      // TextField để hiển thị số mình vừa nhấn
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

  String callId = '';
  var check = '';
  checkConfirm() {
    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        print("[CHECK CALL STATE] ${event.state.toString()}");
        setState(() {
          check = event.state.toString();
        });
        if (check == 'CallStateEnum.CONFIRMED') {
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
        } else if (event.state.toString() == 'CallStateEnum.CONNECTING') {
          String direct = MifoneSdkFlutter.instance.callDirect();
          if (direct == "INCOMING") {
            String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
            String callId = MifoneSdkFlutter.instance.getCallId();
            CallService().makeFakeCallInComing(
                callId: callId, name: remoteCall, phone: remoteCall);
            CallService().listenerEvent(onEvent, context, callId, remoteCall);
            print("INCOMING CALL 1:  $direct");
          }
        } else if (check == 'CallStateEnum.ENDED' ||
            check == 'CallStateEnum.FAILED') {
          Navigator.pop(
              context,
              {"from":"call_screen"}
          );
          CallService().endAllCalls();
          setState(() {
            isCheckEnableButton = false;
          });
          // Navigator.pushAndRemoveUntil(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => const HomeScreen(),
          //   ),
          //   ModalRoute.withName(RoutePaths.screen_home),
          // );
        } else if (check == "CallStateEnum.STREAM") {
          updateCallState(CallStateEnum.STREAM);
        } else if (check == "CallStateEnum.PROGRESS") {
          updateCallState(CallStateEnum.PROGRESS);
        }
      },
    );
  }

  onEvent(event) {
    return event;
  }

  void updateCallState(CallStateEnum newState) {
    lastStreamState = newState;
    print("[CHECK CALL STATE] ${lastStreamState.toString()}");

    if (lastStreamState == CallStateEnum.STREAM && !hasLastStreamState) {
      setState(() {
        isCheckEnableButton = true;
      });
    }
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

  void _toggleSpeaker() {
    setState(() {
      _speakerOn = !_speakerOn;
    });
    MifoneSdkFlutter.instance.handleSpeaker(_speakerOn);
  }

  void _toggleMute() {
    setState(() {
      checkMute = !checkMute;
    });
    MifoneSdkFlutter.instance.handleMute(checkMute);
  }

  @override
  Widget build(BuildContext context) {
    checkConfirm();
    Size sizeScreen = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.green,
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
                  color: Colors.white,
                ),
                child: Center(
                    child: Text(
                  widget.remoteCall.isEmpty ? "U" : widget.remoteCall[0],
                  style: const TextStyle(
                      fontSize: 20,
                      color: Color.fromARGB(255, 241, 92, 46),
                      fontWeight: FontWeight.w600),
                )),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                widget.remoteCall,
                style: const TextStyle(color: Colors.white, fontSize: 25),
              ),
              const SizedBox(
                height: 10,
              ),
              ValueListenableBuilder<String>(
                valueListenable: _dotsNotifier,
                builder: (context, value, child) {
                  return Text(
                    checkConfir ? timeText : 'Calling$value',
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                    ),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: isCheckEnableButton
                        ? () {
                            _toggleMute();
                          }
                        : null,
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
                                color: checkMute ? Colors.white : Colors.green,
                                borderRadius: BorderRadius.circular(100)),
                            child: Icon(
                                checkMute ? Icons.mic_off_outlined : Icons.mic,
                                color: checkMute ? Colors.black : Colors.white,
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
                    onTap: isCheckEnableButton
                        ? () {
                            setState(() {
                              checkKeyboard = true;
                              _showSimpleDialog();
                            });
                          }
                        : null,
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
                                color: Colors.green,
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
                    onTap: isCheckEnableButton
                        ? () {
                            _toggleSpeaker();
                          }
                        : null,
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
                                color: _speakerOn ? Colors.white : Colors.green,
                                borderRadius: BorderRadius.circular(100)),
                            child: Icon(
                                _speakerOn
                                    ? Icons.volume_up
                                    : Icons.volume_down,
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
                       MifoneSdkFlutter.instance.hangup();
                      // Navigator.push(
                      //     context,
                      //     MaterialPageRoute(
                      //       builder: (context) => const HomeScreen(),
                      //     )).then((value) => {
                      //       MifoneSdkFlutter.instance.hangup(),
                      //       CallService().endAllCalls(),
                      //       setState(() {
                      //         isCheckEnableButton = false;
                      //       })
                      //     });
                    },
                    icon: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                    ),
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
