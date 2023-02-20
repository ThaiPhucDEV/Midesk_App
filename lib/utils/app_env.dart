import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnvironment {
  AppEnvironment({required this.version});

  String? version;
  //DEV
  String url = dotenv.get('DEV_URL_V3');
  String baseV2 = dotenv.get('DEV_URL_V2');

  // PRD
  String url_prd = dotenv.get('PRD_URL_V3');
  String base_prd_v2 = dotenv.get('PRD_URL_V2');

  String getApiURL() {
    if (kReleaseMode) {
      // PRD URL
      // if (version == "v3") {
      //   return url_prd;
      // } else {
      //   return base_prd_v2;
      // }
      if (version == "v3") {
        return url;
      } else {
        return baseV2;
      }
    } else {
      // Dev URL
      if (version == "v3") {
        return url;
      } else {
        return baseV2;
      }
    }
  }
}
