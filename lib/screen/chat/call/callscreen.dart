import 'dart:async';
import 'package:flutter/material.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/service/context_service.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import '../../home_screen/home_screen.dart';
import 'widgets/action_button.dart';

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

  //Map<String, Call> calls = {};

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
        print(
            'MifoneSdkFlutter.instance.setEventListener ===================\n');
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
                //callRemote = MifoneSdkFlutter.instance.getRemoteIdentity();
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
                widget.remoteCall ?? 'Unknown',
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
                children: [
                  optionCall(
                      icon: Icon(
                        checkMute ? Icons.mic_off_outlined : Icons.mic,
                        color: checkMute ? Colors.white : Colors.grey[350],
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
                        checkSpeaker
                            ? Icons.volume_up_outlined
                            : Icons.volume_down,
                        color: checkSpeaker ? Colors.white : Colors.grey[350],
                      ),
                      onPressed: () {
                        checkSpeaker = !checkSpeaker;
                        MifoneSdkFlutter.instance.handleSpeaker(!checkSpeaker);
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
                      ContextService.instance.goBack();
                      MifoneSdkFlutter.instance.hangup();
                      CallService().endAllCalls();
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
