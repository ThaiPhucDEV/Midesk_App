import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ToastDialog {
  void showLoadingToast() {
    Widget indicator = const CircularProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
    );

    var toast = Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            indicator,
            const SizedBox(height: 10),
            const Text(
              "Đang tải...",
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );

    Fluttertoast.showToast(
      msg: "",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.transparent,
      textColor: Colors.transparent,
      fontSize: 16.0,
    );
  }

  void showLoaderDialog(BuildContext context, String toggle) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          const SizedBox(
            width: 30,
            height: 30,
            child:  SpinKitRotatingCircle(
              color: Colors.red,
              size: 20.0,
            ),
          ),
          Container(
              margin: const EdgeInsets.only(left: 20),
              child: Text(toggle)),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );

    Timer(const Duration(seconds: 2), () {
      Navigator.pop(context);
    });
  }
}
