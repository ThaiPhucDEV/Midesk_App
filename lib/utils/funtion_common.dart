import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/service/service_location.dart';

import '../lang/l10n/language_constant.dart';

class functionCommon {
  //text
  static String textCategory(List<String> list) {
    print(list);
    if (list.isEmpty) {
      return '';
    }
    return list.reduce((value, element) => '$value/$element');
  }

  textSub(String data) {
    return Text(
      data,
      style: TextStyle(color: kBlackColor),
    );
  }

  static String getAlert(String data) {
    switch (data) {
      case "Successfully" || "Successfully!":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .success;
      case "Create Failed":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .fail;
      case "Failed":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .fail;
      case "Page not found":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .errorMergeChild;
      case "Data already exists!":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .duplicates;
      case "This phone already exists, Please try again! ":
        return translation(
                locator<NavigationService>().navigatorKey.currentContext!)
            .existsPhone;
    }
    return '';
  }

//icon file
  dynamic iconFile(var files) {
    var type;
    if (files == 'pdf') {
      type = SvgPicture.asset(
        'assets/icon/pdf-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'docx') {
      type = SvgPicture.asset(
        'assets/icon/docx-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'png' || files == 'jpg') {
      type = SvgPicture.asset(
        'assets/icon/image-com.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'xlsx') {
      type = SvgPicture.asset(
        'assets/icon/excel.svg',
        height: 25.0,
        width: 25.0,
      );
    }
    return type ??
        SvgPicture.asset(
          'assets/icon/nulldata.svg',
          height: 30.0,
          width: 30.0,
        );
  }
  //File , get image from stogae,pdf,...
}
