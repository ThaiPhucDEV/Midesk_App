// ignore_for_file: sort_child_properties_last

import 'dart:async';
import 'dart:math';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:midesk/libs/ripple_animations.dart';

class PulseAvatar extends StatefulWidget {
  @override
  _PulseAvatarState createState() => _PulseAvatarState();
}

class _PulseAvatarState extends State<PulseAvatar> {
  double rippleRadius = 0.0;

  void startRippleAnimation() {
    setState(() {
      rippleRadius = 100.0;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        rippleRadius = 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      RippleAnimation(
        child: Pulse(
          duration: const Duration(seconds: 1),
          child: Material(
            elevation: 6.0, // Đặt giá trị elevation ở đây
            shape: const CircleBorder(),
            child: Container(
              width: 140,
              height: 140,
              padding: const EdgeInsets.all(5.0),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: const CircleAvatar(
                radius: 40,
                backgroundImage: AssetImage("assets/images/user_5.png"),
              ),
            ),
          ),
        ),
        color: Colors.blue.shade50,
        delay: const Duration(milliseconds: 400),
        repeat: true,
        minRadius: 100,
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
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return RippleAnimation(
      child: Pulse(
          duration: const Duration(seconds: 1),
          child: GestureDetector(
            onPanStart: (details) {
              setState(() {
                _isDragging = true;
              });
            },
            onPanEnd: (details) {
              setState(() {
                _isDragging = false;
              });
              widget.onPressed();
            },
            child: Material(
              elevation: _isDragging ? 8.0 : 4.0,
              shape: const CircleBorder(),
              child: AnimatedContainer(
                width: 65.0,
                height: 65.0,
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.all(_isDragging ? 16.0 : 8.0),
                decoration: ShapeDecoration(
                  color:
                      _isPressed ? widget.color.withOpacity(0.8) : widget.color,
                  shape: const CircleBorder(),
                ),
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
          )),
      color: const Color.fromARGB(158, 227, 242, 253),
      delay: const Duration(milliseconds: 400),
      repeat: true,
      minRadius: 60,
      ripplesCount: 3,
      duration: const Duration(milliseconds: 6 * 500),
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

class DraggableButton extends StatefulWidget {
  @override
  _DraggableButtonState createState() => _DraggableButtonState();
}

class _DraggableButtonState extends State<DraggableButton> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        setState(() {
          _isDragging = true;
        });
      },
      onPanEnd: (details) {
        setState(() {
          _isDragging = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(_isDragging ? 16.0 : 8.0),
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(_isDragging ? 20.0 : 10.0),
        ),
        child: Text(
          'Drag Me',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
