import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/subject_textFied.dart';
import 'package:midesk/service/service_location.dart';

import '../components/text_customize.dart';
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

  Widget iconChannel(String? channel) {
    if (channel == "zalo") {
      return Image.asset('assets/images/zalo_icon.png');
    } else if (channel == "web") {
      return Icon(FontAwesomeIcons.chrome, size: 14.0, color: Colors.green.withOpacity(0.7));
    } else if (channel == "instagram") {
      return Icon(FontAwesomeIcons.instagram, size: 14.0, color: Colors.red.withOpacity(0.7));
    } else if (channel == "chat") {
      return SvgPicture.asset('assets/icon/livechat.svg', color: Colors.blue.withOpacity(0.6));
    } else if (channel == "api") {
      return Icon(FontAwesomeIcons.adn, size: 14.0, color: kBtnOrange.withOpacity(0.7));
    } else if (channel == "youtube") {
      return Icon(FontAwesomeIcons.youtube, size: 14.0, color: kRedColor.withOpacity(0.7));
    } else if (channel == "voice") {
      return SvgPicture.asset(
        'assets/icon/icon-phone-mess.svg',
        color: Colors.green.withOpacity(0.7),
      );
    } else if (channel == "videocall") {
      return Icon(FontAwesomeIcons.video, size: 14.0, color: kBlueColor.withOpacity(0.7));
    } else if (channel == "viber") {
      return Icon(FontAwesomeIcons.puzzlePiece, size: 14.0, color: kBlackColor.withOpacity(0.7));
    } else if (channel == "facebook") {
      return Icon(FontAwesomeIcons.facebook, size: 14.0, color: kBlueColor.withOpacity(0.7));
    } else if (channel == "birthday") {
      return Icon(FontAwesomeIcons.puzzlePiece, size: 14.0, color: kBlackColor.withOpacity(0.7));
    } else if (channel == "email") {
      return Icon(FontAwesomeIcons.envelope, size: 14.0, color: kBlackColor.withOpacity(0.7));
    } else if (channel == "vinid") {
      return Icon(FontAwesomeIcons.puzzlePiece, size: 14.0, color: kBlackColor.withOpacity(0.7));
    } else {
      return Icon(FontAwesomeIcons.puzzlePiece, size: 14.0, color: kBlackColor.withOpacity(0.7));
    }
  }

  static String getAlert(String data) {
    var nagivator = translation(locator<NavigationService>().navigatorKey.currentContext!);
    switch (data) {
      case "Successfully" || "Successfully!":
        return nagivator.success;
      case "Create Failed":
        return nagivator.fail;
      case "duplicate":
        return nagivator.existsData;
      case "You can not merge the child type ticket":
        return nagivator.failMergeChildTypeTicket;
      case "Failed":
        return nagivator.fail;
      case "Phone number can\'t contain characters! ":
        return nagivator.alertContainCharacter;
      case "Page not found":
        return nagivator.errorMergeChild;
      case "Data already exists!":
        return nagivator.existsData;
      case "This phone already exists, Please try again! ":
        return nagivator.existsPhone;
    }
    return 'nulls';
  }

  static String titlePriority(String title) {
    var nagivator = translation(locator<NavigationService>().navigatorKey.currentContext!);
    switch (title) {
      case 'Urgent':
        return nagivator.urgent;
      case 'High':
        return nagivator.high;
      case 'Normal':
        return nagivator.normal;
      case 'Low':
        return nagivator.low;
      default:
        return "-";
    }
  }

//icon file
  dynamic iconFile(var files, String link) {
    Widget type;
    files;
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
    return Image.asset(
      'assets/icon/unknow-file.png',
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

  dialogChangeData() {
    showDialog(
        context: locator.get<NavigationService>().navigatorKey.currentContext!,
        builder: (context) {
          return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              child: SizedBox(
                  height: 175.0,
                  child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4.0, top: 8.0),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              translation(context).cancel,
                              style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(height: 15.0),
                          Text(
                            translation(context).alertChangeInformation,
                            style: TextStyleCustom.dynamicLightTextStyle(fontSize: 16),
                          ),
                        ]),
                      ),
                    ),
                    Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          TextButton(
                              child: Text(translation(context).cancel),
                              onPressed: () {
                                Navigator.of(context).pop();
                              }),
                          TextButton(
                              child: Text("OK"),
                              onPressed: () {
                                Navigator.of(context).popUntil((route) => route.isFirst);
                              })
                        ]))
                  ])));
        });
  }

  buildItem(String type) {
    return type != ""
        ? Container(
            padding: const EdgeInsets.only(left: 0.0, right: 5.0),
            child: Container(
                decoration:
                    BoxDecoration(border: Border.all(width: 0.3), borderRadius: const BorderRadius.all(Radius.circular(4.0))),
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
                    child: Row(children: [
                      SvgPicture.asset('assets/icon/share-icon.svg', height: 10.0, width: 10.0),
                      Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: Text(buildItemChaCon(type).toUpperCase(),
                              style: const TextStyle(fontSize: 8.0, color: Colors.black)))
                    ]))))
        : const SizedBox();
  }
}
