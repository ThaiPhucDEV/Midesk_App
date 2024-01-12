// ignore_for_file: non_constant_identifier_names

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:midesk/utils/preference_utils.dart';

class AppEnvironment {
  // PRD
  String url = dotenv.get('PRD_URL', fallback: '');
  String url_chat_base_prd = dotenv.get('SOCKET_URL_PRD', fallback: '');
  String url_view_base_prd = dotenv.get('SOCKET_URL_VIEW_PRD', fallback: '');
  //DEV
  String url_dev = dotenv.get('DEV_URL', fallback: '');
  String url_chat_base = dotenv.get('SOCKET_URL', fallback: '');
  String url_view_base = dotenv.get('SOCKET_URL_VIEW', fallback: '');

  String getApiURL() {
    // if (PreferenceUtils.getString("customDomain") != null) {
    //   return PreferenceUtils.getString("customDomain")!;
    // }
    if (kDebugMode) {
      return url;
    } else if (kReleaseMode) {
      return url;
    }
    return PreferenceUtils.domain;
  }

  String getSocketURL(String type) {
    if (kReleaseMode) {
      if (type.contains('chat')) {
        return url_chat_base_prd;
      } else if (kDebugMode) {
        return url_view_base_prd;
      }
      return PreferenceUtils.domainSocketChat;
    } else if (kDebugMode) {
      if (type.contains('chat')) {
        return url_chat_base_prd;
      } else if (kDebugMode) {
        return url_view_base_prd;
      }
      return PreferenceUtils.domainSocketTicket;
    } else {
      return '';
    }
  }

  Future<Map<String, String>> parseStringToMap({String assetsFileName = '.env'}) async {
    final lines = await rootBundle.loadString(assetsFileName);
    Map<String, String> environment = {};
    for (String line in lines.split('\n')) {
      line = line.trim();
      if (line.contains('=') //Set Key Value Pairs on lines separated by =
          &&
          !line.startsWith(RegExp(r'=|#'))) {
        //No need to add emty keys and remove comments
        List<String> contents = line.split('=');
        environment[contents[0]] = contents.sublist(1).join('=');
      }
    }
    return environment;
  }
}
