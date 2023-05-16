import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnvironment {
  AppEnvironment({required this.version, required this.type});

  String? version;
  String type = '';
  //DEV
  String url = dotenv.get('DEV_URL_V3', fallback: '');
  String baseV2 = dotenv.get('DEV_URL_V2', fallback: '');

  // PRD
  String url_prd = dotenv.get('PRD_URL_V3', fallback: '');
  String base_prd_v2 = dotenv.get('PRD_URL_V2', fallback: '');

  String getApiURL() {
    if (kReleaseMode) {
      // PRD URL
      // if (version == "v3") {
      //   return url_prd;
      // } else {
      //   return base_prd_v2;
      // }
      // Chia moi truong
      if (version == "v2") {
        return url_prd;
      } else {
        return base_prd_v2;
      }
    } else {
      // Dev URL
      if (version == "v3") {
        return url_prd;
      } else {
        return base_prd_v2;
      }
    }
  }

  Future<Map<String, String>> parseStringToMap(
      {String assetsFileName = '.env'}) async {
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
