// ignore_for_file: library_private_types_in_public_api

import 'dart:async';

import 'package:flutter/material.dart';

class CallingDots extends StatefulWidget {
  const CallingDots({super.key});

  @override
  _CallingDotsState createState() => _CallingDotsState();
}

class _CallingDotsState extends State<CallingDots>
    with SingleTickerProviderStateMixin {
  late Timer _timerDots;
  late ValueNotifier<String> _dotsNotifier;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();

    _dotsNotifier = ValueNotifier<String>('.');

    _startTimer();
  }

  void _startTimer() {
    _timerDots = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _dotCount = (_dotCount + 1) % 4;
      _dotsNotifier.value = '.' * _dotCount;
    });
  }

  void _stopTimer() {
    _timerDots.cancel();
  }

  @override
  void dispose() {
    _stopTimer();
    _dotsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: _dotsNotifier,
      builder: (context, dots, child) {
        return Text(
          'Calling $dots',
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
          ),
        );
      },
    );
  }
}
