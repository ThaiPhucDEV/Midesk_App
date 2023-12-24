import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Wifi extends StatefulWidget {
  const Wifi({Key? key}) : super(key: key);

  @override
  State<Wifi> createState() => _WifiState();
}

class _WifiState extends State<Wifi> {
  var defaultPlatform = const MethodChannel('samples.flutter.dev/wifi');
  String data = 'wifi1';
  bool check = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WIFI')),
      body: Center(
          child: GestureDetector(
        child: Text(getTa(data)),
        onTap: () {
          checkInternet();
          print(data);
        },
      )),
    );
  }

  String getTa(String data) {
    if (data == 'true') {
      return "Co wifi";
    } else if (data == "false") {
      return "không có wifi";
    } else {
      return 'aa';
    }
  }

  Future<void> checkInternet() async {
    try {
      final result = await defaultPlatform.invokeMethod("checkInternet");
      data = '$result';
    } on PlatformException catch (e) {
      data = "Wifi level: '${e.message}'.";
    }
    setState(() {
      data;
    });
  }
}
