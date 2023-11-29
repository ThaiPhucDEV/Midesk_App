import 'package:flutter/material.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

import '../service/service_location.dart';

// ignore: camel_case_types
class getDateMonthLanguage {
  static getTitle(String data) {
    BuildContext context =
        locator<NavigationService>().navigatorKey.currentContext!;
    var trans = translation(context);
    switch (data) {
      case "Jan":
        return translation(context).jan;
      case "Feb":
        return translation(context).feb;
      case "Mar":
        return translation(context).mar;
      case "Apr":
        return translation(context).apr;
      case "May":
        return translation(context).may;
      case "Jun":
        return translation(context).jun;
      case "Jul":
        return translation(context).jul;
      case "Aug":
        return translation(context).aug;
      case "Sep":
        return translation(context).sep;
      case "Oct":
        return translation(context).oct;
      case "Nov":
        return translation(context).nov;
      case "Dec":
        return translation(context).dec;
      case "Yesterday":
        return translation(context).yesterday;
      case "hours":
        return translation(context).hours;
      case "mins ago":
        return translation(context).minsago;
      case "Monday":
        return translation(context).mon;
      case "Tuesday":
        return translation(context).tue;
      case "Wednesday":
        return translation(context).wed;
      case "Thursday":
        return translation(context).thu;
      case "Friday":
        return translation(context).fri;
      case "Saturday":
        return translation(context).sat;
      case "Sunday":
        return translation(context).sun;
      default:
        return data;
    }
  }
}
