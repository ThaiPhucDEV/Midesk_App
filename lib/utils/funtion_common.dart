import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/service/service_location.dart';

import '../lang/l10n/language_constant.dart';

class FunctionCommon {
  //text
  static String textCategory(List<String> list) {
    print(list);
    if (list.isEmpty) {
      return '';
    }
    return list.reduce((value, element) => '$value/$element');
  }

  textSub(String data) {
    return Text(data, style: const TextStyle(color: kBlackColor));
  }

  static String getInternal(String name) {
    switch (name) {
      case 'Internal Note':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).internal;
      case 'Public Reply':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).public;
      default:
        return "";
    }
  }

  static BoxDecoration boxDecoration({double size = 12.0, Color color = Colors.grey}) {
    return BoxDecoration(borderRadius: BorderRadius.circular(size), color: color);
  }

  static String titleStatus(String title) {
    switch (title) {
      case 'New' || "new":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).news;
      case 'Open' || "open":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).open;
      case 'Pending' || 'pending':
        return "Pending";
      case 'Solved' || "solved":
        return "Solved";
      default:
        return "-";
    }
  }

  static String getAlert(String data) {
    switch (data) {
      case "Successfully" || "Successfully!":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).success;
      case "Create Failed":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).fail;
      case "duplicate":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).existsData;
      case "You can not merge the child type ticket":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).failMergeChildTypeTicket;
      case "Failed":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).fail;
      case "Phone number can\'t contain characters! ":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).alertContainCharacter;
      case "Page not found":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).errorMergeChild;
      case "Data already exists!":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).existsData;
      case "This phone already exists, Please try again! ":
        return translation(locator<NavigationService>().navigatorKey.currentContext!).existsPhone;
    }
    return 'nulls';
  }

  static String titlePriority(String title) {
    switch (title) {
      case 'Urgent':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).urgent;
      case 'High':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).high;
      case 'Normal':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).normal;
      case 'Low':
        return translation(locator<NavigationService>().navigatorKey.currentContext!).low;
      default:
        return "-";
    }
  }

//icon file
  dynamic iconFile(var files, String link) {
    Widget type;
    if (files == 'pdf') {
      return type = SvgPicture.asset(
        'assets/icon/pdf-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'docx') {
      return type = SvgPicture.asset(
        'assets/icon/docx-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'png' || files == 'jpg') {
      return type = ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: SizedBox(width: 80.0, height: 80.0, child: CachedNetworkImage(imageUrl: link, fit: BoxFit.fill)),
      );
    } else if (files == 'xlsx') {
      return type = SvgPicture.asset(
        'assets/icon/excel.svg',
        height: 25.0,
        width: 25.0,
      );
    }
    return SvgPicture.asset(
      'assets/icon/nulldata.svg',
      height: 30.0,
      width: 30.0,
    );
  }
  //File , get image from stogae,pdf,...

  String buildItemChaCon(String type) {
    if (type == "parent") {
      return translation(locator<NavigationService>().navigatorKey.currentContext!).parentTicket;
    } else if (type == "child") {
      return translation(locator<NavigationService>().navigatorKey.currentContext!).childTicket;
    } else if (type == "link") {
      return "LINK";
    }
    return "";
  }

  buildItem(String type) {
    return type != ""
        ? Container(
            // width: 45.0,
            padding: const EdgeInsets.only(left: 5.0),
            child: Container(
              decoration: BoxDecoration(border: Border.all(width: 0.5), borderRadius: const BorderRadius.all(Radius.circular(4.0))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 1.0),
                child: Row(children: [
                  SvgPicture.asset(
                    'assets/icon/share-icon.svg',
                    height: 10.0,
                    width: 10.0,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 2.0),
                    child: Text(
                      buildItemChaCon(type).toUpperCase(),
                      style: const TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  )
                ]),
              ),
            ),
          )
        : const SizedBox();
  }
}
