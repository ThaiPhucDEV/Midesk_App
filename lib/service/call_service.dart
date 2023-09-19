// ignore_for_file: use_build_context_synchronously, empty_catches

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkeep/flutter_callkeep.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/service/service_location.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:uuid/uuid.dart';

import '../screen/navigation/router.dart';

class Call {
  Call(this.number);
  String number;
  bool held = false;
  bool muted = false;
}

class CallService {
  late String _currentUuid;
  late final Uuid _uuid;
  static final Map<String, String> _callIdToUUIDMap = {};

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

    if (_callIdToUUIDMap.containsKey(callId)) {
      _currentUuid = _callIdToUUIDMap[callId]!;
    } else {
      _currentUuid = const Uuid().v4();
      _callIdToUUIDMap[callId] = _currentUuid;
    }

    final config = CallKeepIncomingConfig.fromBaseConfig(
      config: callKeepBaseConfig,
      uuid: _currentUuid,
      contentTitle: "MiDesk Incoming Call",
      hasVideo: false,
      handle: phone,
      callerName: name,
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
                locator<NavigationService>().navigatorKey.currentContext!,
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
    MifoneSdkFlutter.instance.hangup();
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
      return calls[0];
    } else {
      _currentUuid = "";
      return null;
    }
  }

  void checkAndNavigationCallingPage({required BuildContext context}) async {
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

  void makeCall(String phone, BuildContext context) {
    if (MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneSdkFlutter.instance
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
      MifoneSdkFlutter.instance.makeCall(phone); // 0768673001 // 0938790617
      Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => CallScreenWidget(phone),
          ));
    }
  }

  incomingCallSIP(BuildContext context) {
    // if (!(MifoneSdkFlutter.instance
    //         .getRegisteredState()
    //         .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
    //     MifoneSdkFlutter.instance
    //         .getRegisteredState()
    //         .contains("RegistrationStateEnum.NONE") ||
    //     MifoneSdkFlutter.instance
    //         .getRegisteredState()
    //         .contains("RegistrationStateEnum.UNREGISTERED"))) {
      
    // }
    MifoneSdkFlutter.instance.setEventListener(
        (event) {
          print("[DEBUG] State Call " + event.state.toString());
          if (event.state.toString() == 'CallStateEnum.CONNECTING') {
            String direct = MifoneSdkFlutter.instance.callDirect();
            if (direct == "INCOMING") {
              String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
              String callId = MifoneSdkFlutter.instance.getCallId();
              CallService().makeFakeCallInComing(
                  callId: callId, name: remoteCall, phone: remoteCall);
              CallService().listenerEvent(onEvent, context, callId, remoteCall);
              print("INCOMING CALL 1:  $direct");
            }
          } else if (event.state.toString() ==
              'CallStateEnum.CALL_INITIATION') {
            String direct = MifoneSdkFlutter.instance.callDirect();
            if (direct == "INCOMING") {
              String remoteCall = MifoneSdkFlutter.instance.getRemoteIdentity();
              String callId = MifoneSdkFlutter.instance.getCallId();
              CallService().makeFakeCallInComing(
                  callId: callId, name: remoteCall, phone: remoteCall);
              CallService().listenerEvent(onEvent, context, callId, remoteCall);
              print("INCOMING CALL 2:  $direct");
            }
          } else if (event.state.toString() == 'CallStateEnum.ENDED' ||
              event.state.toString() == 'CallStateEnum.FAILED') {
            CallService().endAllCalls();
            Navigator.pop(context);
          }
        },
      );
  }

  onEvent(event) {
    return event;
  }
}
