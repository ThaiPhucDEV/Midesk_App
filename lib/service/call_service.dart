// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkeep/flutter_callkeep.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:uuid/uuid.dart';

class Call {
  Call(this.number);
  String number;
  bool held = false;
  bool muted = false;
}

class CallService {
  late String _currentUuid;
  late String _callerNameFromPush;
  static Map<String, String> _callIdToUUIDMap = {};

  Future<void> makeFakeCallInComing(
      {required String callId,
      required String name,
      required String phone}) async {
    final callKeepBaseConfig = CallKeepBaseConfig(
      appName: 'Done',
      androidConfig: CallKeepAndroidConfig(
        logo: 'ic_launcher',
        notificationIcon: 'ic_launcher',
        accentColor: '#34C7C2',
      ),
      iosConfig: CallKeepIosConfig(
          iconName: 'Icon',
          maximumCallGroups: 1,
          handleType: CallKitHandleType.generic),
    );

    print("Đây là CallId:  $callId");

    if (_callIdToUUIDMap.containsKey(callId)) {
      // Lấy UUID đã tồn tại cho callId
      _currentUuid = _callIdToUUIDMap[callId]!;
    } else {
      // Tạo UUID mới cho callId
      _currentUuid = Uuid().v4();
      _callIdToUUIDMap[callId] = _currentUuid;
    }

    // var uuid = Uuid().v4();
    // _currentUuid = uuid;

    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: _currentUuid,
      contentTitle: "MiDesk Incoming Call",
      hasVideo: false,
      handle: phone,
      callerName: name,
      //extra: {"data1": "ddwwd", "data2": 'dwqddddd'},
    );
    await CallKeep.instance.displayIncomingCall(config);
  }

  Future<void> listenerEvent(Function? callback, BuildContext context,
      String callId, String number) async {
    try {
      CallKeep.instance.onEvent.listen((event) async {
        if (event == null) return;
        switch (event.type) {
          case CallKeepEventType.callAccept:
            final data = event.data as CallKeepCallData;
            print('call answered: ${data.toMap()}');
            MifoneSdkFlutter.instance.answer();
            Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (context) => CallScreenWidget(number),
                ));
            if (callback != null) callback.call(event);
            break;
          case CallKeepEventType.callDecline:
            final data = event.data as CallKeepCallData;
            print('call declined: ${data.toMap()}');
            MifoneSdkFlutter.instance.hangup();
            endAllCalls();
            //await requestHttp("ACTION_CALL_DECLINE_FROM_DART");
            if (callback != null) callback.call(data);
            break;
          default:
            break;
        }
      });
    } on Exception {}
  }

  initCurrentCall() async {
    var calls = await CallKeep.instance.activeCalls();
    if (calls.isNotEmpty) {
      _currentUuid = calls[0].uuid;
      return calls[0];
    }
  }

  Future<void> endCurrentCall(String callId) async {
    initCurrentCall();
    if (_callIdToUUIDMap.containsKey(callId)) {
      String? uuid = _callIdToUUIDMap[callId];
      await CallKeep.instance.endCall(uuid!);
      _callIdToUUIDMap.remove(callId);
    }
    // initCurrentCall();
    // await CallKeep.instance.endCall(_currentUuid!);
  }

  Future<void> activeCalls() async {
    var calls = await CallKeep.instance.activeCalls();
    print(calls);
  }

  Future<void> endAllCalls() async {
    await CallKeep.instance.endAllCalls();
  }

  Future<CallKeepCallData?> getCurrentCall() async {
    var calls = await CallKeep.instance.activeCalls();
    if (calls.isNotEmpty) {
      _currentUuid = calls[0].uuid;
      _callerNameFromPush = calls[0].callerName!;
      return calls[0];
    } else {
      _currentUuid = "";
      _callerNameFromPush = "";
      return null;
    }
  }

  void checkAndNavigationCallingPage(
      {required BuildContext context}) async {
    var currentCall = await getCurrentCall();
    print('not answered call ${currentCall?.toMap()}');
    if (currentCall != null) {
      // Navigator.push(
      //     context,
      //     CupertinoPageRoute(
      //       builder: (context) => CallScreenWidget(currentCall.callerName!),
      //     ));
    }
  }

  void makeCall(String phone, BuildContext context){
    if (MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.NONE") || MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.UNREGISTERED")) {
      Fluttertoast.showToast(
        msg: "User is not logged in connection!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: const Color.fromARGB(255, 109, 109, 109),
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else if (MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.REGISTERED")) {
      MifoneSdkFlutter.instance
          .makeCall(phone); // 0768673001 // 0938790617
      Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => CallScreenWidget(phone),
          ));
    }
  }
}
