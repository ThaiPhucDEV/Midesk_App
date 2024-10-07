import 'package:flutter/material.dart';

import '../../service/service_singleton.dart';

class MySnackBar {
  static void showSnackBar(BuildContext context,
      {String? title,
      Color? color,
      Color? colorIconClose,
      Widget? icon,
      var duration = const Duration(seconds: 3),
      var behavior = SnackBarBehavior.floating}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
        behavior: behavior,
        content: Row(children: [
          Expanded(
              child: Row(children: [
            (icon ?? const SizedBox()),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title ?? "", style: const TextStyle(fontSize: 14)),
            ),
            InkResponse(
                radius: 15,
                child: Icon(Icons.close, color: colorIconClose ?? Colors.white),
                onTap: () {
                  ScaffoldMessenger.of(locator<NavigationService>().navigatorKey.currentContext!).hideCurrentSnackBar();
                })
          ]))
        ]),
        // margin: EdgeInsets.only(bottom: _deviceHight! - 140, right: 40, left: 40),
        duration: duration,
      ),
    );
  }
}
