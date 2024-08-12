// // ignore_for_file: use_build_context_synchronously, empty_catches
//
// import 'dart:async';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_callkeep/flutter_callkeep.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:midesk/libs/dart_sip/src/mifone_helper.dart';
// import 'package:midesk/main.dart';
// import 'package:midesk/screen/chat/call/callscreen.dart';
// import 'package:midesk/screen/chat/call/test.dart';
// import 'package:midesk/service/mifone_service.dart';
// import 'package:midesk/utils/preference_utils.dart';
// import 'package:uuid/uuid.dart';
//
// class CallService {
//   late String _currentUuid;
//   late final Uuid _uuid;
//   static final Map<String, String> _callIdToUUIDMap = {};
//
//   static final CallService _instance = CallService._internal();
//
//   factory CallService() {
//     return _instance;
//   }
//
//   CallService._internal();
//
//   void initialize() {
//     // Initialize any necessary variables here
//     _uuid = Uuid();
//     initCurrentCall();
//     listenerEvent(onEvent);
//   }
//
//   Future<void> displayCallInComing(
//       {required String callId, required String name, required String phone}) async {
//     final callKeepBaseConfig = CallKeepBaseConfig(
//       appName: 'Done',
//       androidConfig: CallKeepAndroidConfig(
//         logo: 'ic_launcher',
//         notificationIcon: 'ic_launcher',
//         accentColor: '#34C7C2',
//       ),
//       iosConfig: CallKeepIosConfig(
//           iconName: 'Icon', maximumCallGroups: 1, handleType: CallKitHandleType.generic),
//     );
//
//     if (_callIdToUUIDMap.containsKey(callId)) {
//       _currentUuid = _callIdToUUIDMap[callId]!;
//     } else {
//       _currentUuid = const Uuid().v4();
//       _callIdToUUIDMap[callId] = _currentUuid;
//     }
//
//     final config = CallKeepIncomingConfig.fromBaseConfig(
//       config: callKeepBaseConfig,
//       uuid: _currentUuid,
//       contentTitle: "MiDesk Incoming Call",
//       hasVideo: false,
//       handle: phone,
//       callerName: name,
//     );
//     await CallKeep.instance.displayIncomingCall(config);
//   }
//
//   Future<void> listenerEvent(Function? callback) async {
//     try {
//       CallKeep.instance.onEvent.listen((event) async {
//         if (event == null) return;
//         switch (event.type) {
//           case CallKeepEventType.callAccept:
//             final data = event.data as CallKeepCallData;
//
//             if (callback != null) callback.call(data);
//             break;
//           case CallKeepEventType.callDecline:
//             final data = event.data as CallKeepCallData;
//             print('call declined: ${data.toMap()}');
//             endAllCalls();
//             MifoneService.instance.setIncomingFlag(false);
//             if (callback != null) callback.call(data);
//             break;
//           default:
//             break;
//         }
//       });
//     } on Exception {}
//   }
//
//   initCurrentCall() async {
//     var calls = await CallKeep.instance.activeCalls();
//     if (calls.isNotEmpty) {
//       _currentUuid = calls[0].uuid;
//       print("[CallKeep] Current call: ${calls[0]}");
//       return calls[0];
//     }
//   }
//
//   Future<void> endCurrentCall(String callId) async {
//     initCurrentCall();
//     if (_callIdToUUIDMap.containsKey(callId)) {
//       String? uuid = _callIdToUUIDMap[callId];
//       await CallKeep.instance.endCall(uuid!);
//       _callIdToUUIDMap.remove(callId);
//     }
//   }
//
//   Future<void> activeCalls() async {
//     var calls = await CallKeep.instance.activeCalls();
//     print(calls);
//   }
//
//   Future<void> endAllCalls() async {
//     await CallKeep.instance.endAllCalls();
//   }
//
//   Future<CallKeepCallData?> getCurrentCall() async {
//     var calls = await CallKeep.instance.activeCalls();
//     if (calls.isNotEmpty) {
//       _currentUuid = calls[0].uuid;
//       return calls[0];
//     } else {
//       _currentUuid = "";
//       return null;
//     }
//   }
//
//   void checkAndNavigationCallingPage(
//       {required BuildContext context, required Call sCall, required MiFoneHelper helper}) async {
//     var currentCall = await getCurrentCall();
//     print('not answered call ${currentCall?.toMap()}');
//     if (currentCall != null) {
//       Navigator.push(
//           context,
//           CupertinoPageRoute(
//             builder: (context) => CallScreenWidget(helper, sCall, sCall.direction),
//           ));
//     }
//   }
//
//   onEvent(event) {
//     return event;
//   }
// }
