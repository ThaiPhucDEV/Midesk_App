import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';

class CallRoute extends Page {
  final SIPUAHelper helper;
  final Call call;
  final String title;

  CallRoute({
    required this.helper,
    required this.call,
    required this.title,
  }) : super(key: ValueKey(title));

  @override
  Route createRoute(BuildContext context) {
    return MaterialPageRoute(
      settings: this,
      builder: (BuildContext context) {
        return CallScreenWidget(
          helper,
          call,
        );
      },
    );
  }
}