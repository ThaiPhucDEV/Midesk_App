import 'package:flutter/cupertino.dart';

class ContextService {
  static NavigatorState? _navigatorState;


  static void init(BuildContext context) {
    _navigatorState = Navigator.of(context);
  }

  static Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _navigatorState!.pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    TO? result,
    Object? arguments,
  }) {
    return _navigatorState!.pushReplacementNamed<T, TO>(
        routeName, result: result, arguments: arguments);
  }

  static void pop<T extends Object?>([T? result]) {
    _navigatorState!.pop(result);
  }

  static void clearContext() {
    Navigator.of(_navigatorState!.context, rootNavigator: true).popUntil((route) => route.isFirst);
  }
}