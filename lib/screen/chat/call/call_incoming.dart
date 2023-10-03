// ignore_for_file: must_be_immutable, no_leading_underscores_for_local_identifiers, unused_element, library_private_types_in_public_api, sort_child_properties_last, unrelated_type_equality_checks

import 'dart:async';
import 'dart:math';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:midesk/libs/ripple_animations.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/chat/call/widgets/action_button.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';

class CallIncomingWidgets extends StatefulWidget {
  CallIncomingWidgets(this.remoteCall, this.typeCall, {super.key});
  String remoteCall;
  String typeCall;
  @override
  _MyCallIncomingWidget createState() => _MyCallIncomingWidget();
}

class _MyCallIncomingWidget extends State<CallIncomingWidgets> {
  String _timeLabel = '00:00';
  late Timer _timer;
  bool acceptCall = false;

  var check = '';

  bool checkMute = false;
  bool checkSpeaker = true;
  bool _speakerOn = false;
  bool checkKeyboard = false;
  bool _showNumPad = false;
  bool isCheckEnableButton = false;

  bool isInCall = false;
  bool isCallActive = true;

  CallStateEnum lastStreamState = CallStateEnum.CALL_INITIATION;
  bool hasLastStreamState = false;

  @override
  void initState() {
    super.initState();
    if(widget.typeCall == 'Call Outgoing'){
      isInCall = false;
    }
  }

  checkConfirm() {
    MifoneSdkFlutter.instance.setEventListener(
      (event) {
        print("[CHECK CALL STATE] ${event.state.toString()}");
        if (event.state.toString() == 'CallStateEnum.CONFIRMED') {
        } else if (event.state.toString() == 'CallStateEnum.CONNECTING') {
          acceptCall = true;
          // isCheckEnableButton = true;
          _startTimer();
        } else if (event.state.toString() == 'CallStateEnum.ENDED' ||
            event.state.toString() == 'CallStateEnum.FAILED') {
          // isCheckEnableButton = false;
          _backToDialPad();
        } else if (event.state.toString() == "CallStateEnum.STREAM") {
          //updateCallState(CallStateEnum.STREAM);
        } else if (event.state.toString() == "CallStateEnum.PROGRESS") {
          //updateCallState(CallStateEnum.PROGRESS);
        }
      },
    );
  }

  void updateCallState(CallStateEnum newState) {
    lastStreamState = newState;
    print("[CHECK CALL STATE ENUM] ${lastStreamState.toString()}");

    if (lastStreamState == 'CallStateEnum.STREAM' && !hasLastStreamState) {
      isCheckEnableButton = true;
    }
  }

  _backToDialPad() {
    Navigator.of(context).maybePop(true);
  }

  // Start Timer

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

  //

  Widget _buildContent() {
    final stackWidgets = <Widget>[];

    stackWidgets.addAll(
      [
        Container(
          padding: const EdgeInsets.only(top: 70),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(top: 30, bottom: 20),
                child: Text(
                  !acceptCall ? "Incoming Call" : "",
                  style: const TextStyle(
                      fontSize: 20, color: Color.fromARGB(255, 249, 249, 249)),
                ),
              ),
              PulseAvatar(),
              Container(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  children: [
                    Text(
                      widget.remoteCall,
                      style: const TextStyle(
                          fontSize: 30,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      !acceptCall ? widget.remoteCall : _timeLabel,
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.grey.shade50,
                      ),
                    ),
                  ],
                ),
              ),
              !acceptCall ? const SizedBox() : _buildOptionContent(),
            ],
          ),
        ),
      ],
    );

    return Stack(
      children: stackWidgets,
    );
  }

  void _handleDtmf(String tone) {
    MifoneSdkFlutter.instance.handleCallDtmf(tone);
  }

  void _handleKeyPad() {
    setState(() {
      _showNumPad = !_showNumPad;
    });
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
                  // onTap: isCheckEnableButton
                  //     ? () {
                  //         _toggleMute;
                  //       }
                  //     : null,
                  onTap: _toggleMute,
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
                              color: checkMute ? Colors.white : Colors.blue[300],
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
                  // onTap: isCheckEnableButton
                  //     ? () {
                  //         setState(() {
                  //           checkKeyboard = true;
                  //           _showSimpleDialog;
                  //         });
                  //       }
                  //     : null,
                  onTap: _showSimpleDialog,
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
                  // onTap: isCheckEnableButton
                  //     ? () {
                  //         _toggleSpeaker;
                  //       }
                  //     : null,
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
                              color: _speakerOn ? Colors.white : Colors.blue[300],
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

  // Build Widget

  List<Widget> _buildNumPad() {
    final labels = [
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

    return labels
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

  void _handleAccept() async {
    MifoneSdkFlutter.instance.answer();
    setState(() {
      isInCall = true;
      //isCallActive = true;
    });
  }

  void hangUp() {
    MifoneSdkFlutter.instance.hangup();
    Navigator.of(context).maybePop(true);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    if (_timer.isActive) {
      _timer.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    checkConfirm();
    return Scaffold(
      backgroundColor: Colors.blue[300],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildContent(),
            Container(
              padding: const EdgeInsets.only(bottom: 50),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (!isInCall)
                    CircleIconButton(
                      icon: Icons.call,
                      color: Colors.green,
                      onPressed: () {
                        _handleAccept();
                      },
                    ),
                  if (!isInCall)
                    const SizedBox(
                      width: 20,
                    ),
                  if (isCallActive)
                    CircleIconButton(
                      icon: Icons.call_end,
                      color: Colors.red,
                      onPressed: () {
                        hangUp();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSimpleDialog() async {
    checkKeyboard = true;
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

class PulseAvatar extends StatefulWidget {
  @override
  _PulseAvatarState createState() => _PulseAvatarState();
}

class _PulseAvatarState extends State<PulseAvatar> {
  double rippleRadius = 0.0;

  void startRippleAnimation() {
    setState(() {
      rippleRadius = 100.0; // Đặt bán kính phát sóng
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        rippleRadius = 0.0; // Đặt bán kính về 0 sau khi phát sóng
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      RippleAnimation(
        child: Pulse(
          duration: const Duration(seconds: 1),
          child: Container(
            padding:
                const EdgeInsets.all(2.0), // Khoảng trắng giữa avatar và viền
            decoration: const BoxDecoration(
              color: Colors.white, // Màu của viền
              shape: BoxShape.circle,
            ),
            child: const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/images/user_2.png"),
            ),
          ),
        ),
        color: Colors.blue.shade50,
        delay: const Duration(milliseconds: 500),
        repeat: true,
        minRadius: 75,
        ripplesCount: 4,
        duration: const Duration(milliseconds: 6 * 500),
      ),
    ]);
  }
}

class PulseText extends StatefulWidget {
  final String text;

  PulseText({required this.text});

  @override
  _PulseTextState createState() => _PulseTextState();
}

class _PulseTextState extends State<PulseText> {
  @override
  Widget build(BuildContext context) {
    return Pulse(
      duration: const Duration(seconds: 1),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        child: AnimatedTextKit(
          animatedTexts: [
            TyperAnimatedText(widget.text),
          ],
        ),
      ),
    );
  }
}

class Pulse extends StatefulWidget {
  final Duration duration;
  final Widget child;

  Pulse({required this.duration, required this.child});

  @override
  _PulseState createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: widget.duration,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1, end: 1.2).animate(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class CircleIconButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const CircleIconButton({
    Key? key,
    required this.icon,
    required this.color,
    required this.onPressed,
  }) : super(key: key);

  @override
  _CircleIconButtonState createState() => _CircleIconButtonState();
}

class _CircleIconButtonState extends State<CircleIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Pulse(
      duration: const Duration(seconds: 1),
      child: Ink(
        decoration: ShapeDecoration(
          color: _isPressed ? widget.color.withOpacity(0.8) : widget.color,
          shape: const CircleBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: IconButton(
            icon: Icon(
              widget.icon,
              color: Colors.white,
              size: 25,
            ),
            onPressed: () {
              setState(() {
                _isPressed = !_isPressed;
              });
              widget.onPressed();
            },
          ),
        ),
      ),
    );
  }
}

class SoundWavePainter extends CustomPainter {
  final double value;

  SoundWavePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final maxRadius = min(centerX, centerY);

    final numberOfCircles = 6;
    final radiusStep = maxRadius / numberOfCircles;

    for (int i = 0; i < numberOfCircles; i++) {
      final currentRadius = radiusStep * (i + 1);
      final currentAlpha = (255 * (1.0 - value)).toInt();
      paint.color = paint.color.withOpacity(currentAlpha / 255.0);

      canvas.drawCircle(
        Offset(centerX, centerY),
        currentRadius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
