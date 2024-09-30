import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MyNavigator {
  static pop(BuildContext context) {
    return Navigator.pop(context);
  }

  static pushScreen(BuildContext context, dynamic screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }
}
