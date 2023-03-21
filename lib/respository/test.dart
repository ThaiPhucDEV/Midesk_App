import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class InheritedInjection extends InheritedWidget {
  final Widget child;

  InheritedInjection({Key? key, required this.child})
      : super(key: key, child: child);

  static InheritedInjection of(BuildContext context) {
    return (context.dependOnInheritedWidgetOfExactType<InheritedInjection>()
        as InheritedInjection);
  }

  @override
  bool updateShouldNotify(InheritedInjection oldWidget) {
    return true;
  }
}
