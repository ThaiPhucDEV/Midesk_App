import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/network/constants_base.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/utils/aes_cruypto.dart';

import '../network/rest_api.dart';

class CallRepository {
  DioHttpProvider pusherHttpProvider = DioHttpProvider();

  static late CallRepository instance;

  static void init() {
    instance = CallRepository();
    late String url;
    if (kDebugMode) {
      url = dotenv.env['PUSHER_URL_DEV'] ?? "";
    } else {
      url = dotenv.env['PUSHER_URL_PRD'] ?? "";
    }
    instance.pusherHttpProvider.setBaseUrl(url);
  }

  Future<bool> pushEndCallRemain(String callId) async {
    String token = PreferenceUtils.getString("key-tokenFirebase") ?? "";
    DateTime now = DateTime.now();
    SipInfo? sipInfo = DecryptionUtil.getSipInfo();
    String ext = sipInfo!.extension;
    String formattedTime = DateFormat("yyyy/MM/dd", 'vi_VN').format(now);
    Map<String, dynamic> body = {
      "ext": ext,
      'callid': callId,
      "answerToken": token,
      "hashStr":
          md5.convert(utf8.encode(ext + formattedTime + token)).toString(),
    };
    try {
      final value = await pusherHttpProvider
          .dioPostRequest(ConstantBase.pushEndRemainDevice, body: body);
      print("Response pushAnswerToken: $value");
      return value['status'] != 'failed';
    } catch (e) {
      print("Error pushAnswerToken: $e");
      return false;
    }
  }

  Future<bool> checkActiveCall(String callId) async {
    DateTime now = DateTime.now();
    SipInfo? sipInfo = DecryptionUtil.getSipInfo();
    String ext = sipInfo!.extension;
    String formattedTime = DateFormat("yyyy/MM/dd", 'vi_VN').format(now);
    Map<String, dynamic> body = {
      "ext": ext,
      'callid': callId,
      "hashStr":
          md5.convert(utf8.encode(ext + formattedTime + callId)).toString(),
    };
    print("Start check active: $callId");
    final response = await pusherHttpProvider.dioPostRequest(
      ConstantBase.checkActiveCall,
      body: body,
    );
    print("Response check active: $response");
    return response['status'] == 'calling';
  }
}
