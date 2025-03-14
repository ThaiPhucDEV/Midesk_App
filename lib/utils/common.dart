import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:mitek_callkeep/mitek_callkeep.dart';

import '../screen/home_screen/bottomNav/ticket/export/export_main.dart';
import '../screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';

class Common {
  Future<void> getDevicePushTokenVoIP() async {
    String deviceTokenVOIP = await CallKeep.instance.getDevicePushTokenVoIP();
    PreferenceUtils.setString("key-tokenVOIP", deviceTokenVOIP);
    print("[Device Token Push VoIP:  $deviceTokenVOIP]");
  }

  Future getDeviceToken() async {
    FirebaseMessaging.instance.requestPermission();
    FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
    String? deviceToken = await firebaseMessage.getToken();
    return (deviceToken == null) ? "" : deviceToken;
  }

  Future getPlatform() async {
    if (Platform.isAndroid) {
      print("Platform Android");
      return "Android";
    } else if (Platform.isIOS) {
      print("Platform IOS");
      return "IOS";
    }
  }

  Future<String?> getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      IosDeviceInfo iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidDeviceInfo = await deviceInfo.androidInfo;
      print('====DEVICE ID===== ' + '${androidDeviceInfo.id}');
      return androidDeviceInfo.id;
    }
    return null;
  }

  Future<String?> getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }
}

class CustomDropdownButton extends StatefulWidget {
  final List<dynamic> items;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double height;
  final String hint;
  final bool isExpand;
  final double width;
  final double borderRadius;

  const CustomDropdownButton({
    Key? key,
    required this.items,
    this.selectedValue,
    this.isExpand = true,
    required this.onChanged,
    this.hint = 'hint',
    this.height = 0.0,
    this.width = 0.0,
    this.borderRadius = 0.0,
  }) : super(key: key);

  @override
  _CustomDropdownButtonState createState() => _CustomDropdownButtonState();
}

class _CustomDropdownButtonState extends State<CustomDropdownButton> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        isExpanded: widget.isExpand,
        hint: Text(
          widget.hint,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).hintColor,
          ),
        ),
        items: widget.items
            .map((dynamic item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ))
            .toList(),
        value: widget.selectedValue,
        onChanged: widget.onChanged,
        buttonStyleData: ButtonStyleData(
          padding: const EdgeInsets.only(left: 8),
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(width: 0.0, color: Colors.black87),
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 150,
          width: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          height: 40,
        ),
      ),
    );
  }
}
