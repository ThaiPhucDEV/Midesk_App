import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/subject_textFied.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/translateError.dart';

import '../utils/components/text_customize.dart';
import '../lang/l10n/language_constant.dart';
import '../screen/home_screen/bottomNav/ticket/export/export_main.dart';

class Debouncers {
  Timer? _timer;

  Debouncers();

  void run(VoidCallback action, {required int milliseconds}) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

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

  void showMyDialog({String message = ''}) {
    if (locator<NavigationService>().navigatorKey.currentContext != null) {
      showDialog(
          context: locator<NavigationService>().navigatorKey.currentContext!,
          barrierColor: Colors.transparent,
          barrierDismissible: true,
          builder: (context) {
            Future.delayed(const Duration(seconds: 3), () {
              BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationLoggedOut());
              PreferenceUtils.remove("profile");
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => LoginScreen(userRepository: UserRepository()),
                ),
                ModalRoute.withName(RoutePaths.screen_signIn),
              );
            });
            return const AlertDialog(
              title: Text('Expired Token'),
              content: Text('Please log in again'),
            );
          });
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
      case 'Closed' || "closed":
        return "Closed";
      default:
        return "-";
    }
  }

  Widget iconChannel(String? channel, {Color? color}) {
    double sizeIcon = 14.0;
    double opacity = 0.5;
    String img = color != null ? 'assets/icon/zaloGrey.png' : 'assets/images/zalo_icon.png';
    switch (channel) {
      case 'zalo':
        return Image.asset(img, color: color != null ? Colors.grey.withOpacity(0.7) : null);
      case 'sms':
        return Icon(FontAwesomeIcons.commentDots, size: sizeIcon, color: color?.withOpacity(0.7) ?? Colors.green.withOpacity(opacity));
      case 'web':
        return Icon(FontAwesomeIcons.chrome, size: sizeIcon, color: color?.withOpacity(opacity) ?? Colors.green.withOpacity(0.7));
      case 'instagram':
        return Icon(FontAwesomeIcons.instagram, size: sizeIcon, color: color?.withOpacity(opacity) ?? Colors.red.withOpacity(0.7));
      case 'chat':
        return SvgPicture.asset('assets/icon/livechat.svg', color: color?.withOpacity(opacity) ?? Colors.blue.withOpacity(0.6));
      case 'api':
        return Icon(FontAwesomeIcons.adn, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBtnOrange.withOpacity(0.7));
      case 'youtube':
        return Icon(FontAwesomeIcons.youtube, size: sizeIcon, color: color?.withOpacity(opacity) ?? kRedColor.withOpacity(0.7));
      case 'voice':
        return SvgPicture.asset('assets/icon/icon-phone-mess.svg', color: color?.withOpacity(0.7) ?? Colors.green.withOpacity(0.7));
      case 'viber':
        return Icon(FontAwesomeIcons.puzzlePiece, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
      case 'facebook':
        return Icon(FontAwesomeIcons.facebook, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlueColor.withOpacity(0.7));
      case 'birthday':
        return Icon(FontAwesomeIcons.puzzlePiece, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
      case 'videocall':
        return Icon(FontAwesomeIcons.video, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlueColor.withOpacity(0.7));
      case 'email':
        return Icon(FontAwesomeIcons.envelope, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
      case 'webform':
        return Icon(FontAwesomeIcons.wpforms, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
      case 'event':
        return Icon(FontAwesomeIcons.calendarDays, size: sizeIcon, color: color?.withOpacity(0.7) ?? kBlackColor.withOpacity(opacity));
      case 'vinid':
        return Icon(FontAwesomeIcons.puzzlePiece, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
      default:
        return Icon(FontAwesomeIcons.question, size: sizeIcon, color: color?.withOpacity(opacity) ?? kBlackColor.withOpacity(0.7));
    }
  }

  static String getAlert(String data) {
    var navigator = translation(locator<NavigationService>().navigatorKey.currentContext!);
    switch (data) {
      case "Successfully" || "Successfully!" || "Create Successfully!":
        return navigator.success;
      case "Create Failed":
        return navigator.fail;
      case "duplicate":
        return navigator.existsData;
      case "offlineNetwork":
        return navigator.disconnect;
      case "NoInternet":
        return navigator.disconnect;
      case "noInternet":
        return navigator.disconnect;
      case "You can not merge the child type ticket":
        return navigator.failMergeChildTypeTicket;
      case "Failed":
        return navigator.fail;
      case "Phone number can\'t contain characters! ":
        return navigator.alertContainCharacter;
      case "Page not found":
        return navigator.errorMergeChild;
      case "Data already exists!" || "This Phone already exists, Please try again! ":
        return navigator.existsData;
      case 'has internet':
        return navigator.hasNetwork;
      case 'no internet':
        return navigator.noNetwork;
      case "TimeOutException":
        return navigator.titleTimeoutRequest;
      case "ManyRequestException":
        return navigator.alertManyRequest;
      case "BadRequestException":
        return navigator.fail;
      case "DataExists":
        return navigator.fail;
      case "PageNotFoundException":
        return navigator.pageNotFound;
      case "ExpiredTokenPage":
        return navigator.expiredPage;
      case "This phone already exists, Please try again! ":
        return navigator.existsPhone;
    }
    return 'nulls';
  }

  Color colorPriotiry(String priority) {
    switch (priority) {
      case 'Low':
        return kLowPriority;
      case 'Normal':
        return kNormalPriority;
      case 'High':
        return kHighPriority;
      case 'Urgent':
        return kUrgentPriority;
      default:
        return kGreyText;
    }
  }

  static String titlePriority(String title) {
    var naviGator = translation(locator<NavigationService>().navigatorKey.currentContext!);
    switch (title) {
      case 'Urgent':
        return naviGator.urgent;
      case 'High':
        return naviGator.high;
      case 'Normal':
      case 'Medium':
        return naviGator.normal;
      case 'Low':
        return naviGator.low;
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
    } else if (files == 'ppt') {
      return type = SvgPicture.asset(
        'assets/icon/icon-ppt.svg',
        height: 35.0,
        width: 25.0,
      );
    } else if (files == 'docx') {
      return type = SvgPicture.asset(
        'assets/icon/docx-icon.svg',
        height: 35.0,
        width: 25.0,
      );
    } else if (files == 'png' || files == 'jpg') {
      return type = ClipRRect(
        borderRadius: BorderRadius.circular(10.0),
        child: SizedBox(width: 80.0, height: 120.0, child: CachedNetworkImage(imageUrl: link, fit: BoxFit.cover)),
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

  dynamic dialogHandleByStatusCode(String title, String content, VoidCallback onPressed) {
    showDialog(
        context: locator.get<NavigationService>().navigatorKey.currentContext!,
        builder: (context) {
          return CupertinoAlertDialog(
              title: Text(FunctionCommon.getAlert(title)),
              content: Column(children: [const SizedBox(), Text(TranslateError.changeLanguageError(content))]),
              actions: [
                TextButton(
                    onPressed: () {
                      onPressed();
                    },
                    child: const Text('OK'))
              ]);
        });
  }

  dynamic dialogChangeData({bool navigatorSeemore = false, Function? onTap}) {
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${translation(context).cancel} ?",
                                  style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 20),
                                ),
                                // const Icon(Icons.question_mark, size: 20.0),
                              ],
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
                                if (navigatorSeemore) {
                                  onTap!();
                                } else {
                                  Navigator.of(context).popUntil((route) => route.isFirst);
                                }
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
                decoration: BoxDecoration(border: Border.all(width: 0.3), borderRadius: const BorderRadius.all(Radius.circular(4.0))),
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
                    child: Row(children: [
                      SvgPicture.asset('assets/icon/share-icon.svg', height: 10.0, width: 10.0),
                      Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: Text(buildItemChaCon(type).toUpperCase(), style: const TextStyle(fontSize: 8.0, color: Colors.black)))
                    ]))))
        : const SizedBox();
  }
}
