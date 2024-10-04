import 'package:flutter/material.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';

import '../service/service_location.dart';
import 'date_common.dart';

// ignore: camel_case_types
class DateMonthLanguage {
  static String getTitle(String data) {
    BuildContext context = locator<NavigationService>().navigatorKey.currentContext!;
    var trans = translation(context);
    switch (data) {
      case "Jan":
        return trans.jan;
      case "Feb":
        return trans.feb;
      case "Mar":
        return trans.mar;
      case "Apr":
        return trans.apr;
      case "May":
        return trans.may;
      case "Jun":
        return trans.jun;
      case "Jul":
        return trans.jul;
      case "Aug":
        return trans.aug;
      case "Sep":
        return trans.sep;
      case "Oct":
        return trans.oct;
      case "Nov":
        return trans.nov;
      case "Dec":
        return trans.dec;
      case "Yesterday":
        return trans.yesterday;
      case "hours":
        return trans.hours;
      case "mins ago":
        return '${trans.minsago} ${trans.ago.toString().toLowerCase()}';
      case "Monday":
        return trans.mon;
      case "Tuesday":
        return trans.tue;
      case "Wednesday":
        return trans.wed;
      case "Thursday":
        return trans.thu;
      case "Friday":
        return trans.fri;
      case "Saturday":
        return trans.sat;
      case "Sunday":
        return trans.sun;
      case "now":
        return trans.justnow;
      default:
        return data;
    }
  }
}

///convert and parse language,min hours
class TranslateTime {
  static String numberMinHours = '';
  static String displayMinHours(int date) {
    List<String> min = [];
    String minTotal = '';
    var input = DateCommon.getVerboseDateTimeRepresentation(date);
    final splitted = input.split(' ');
    if (int.tryParse(splitted.first) is int) {
      numberMinHours = splitted.first;
    } else {
      numberMinHours = '';
    }
    splitted.removeAt(0);
    min = splitted;
    if (min.isNotEmpty) {
      minTotal = min.join(' ');
      return minTotal;
    } else {
      return input;
    }
  }

//example : Nov => thang m.mot
  static String outPut = '';
  static String getMonth(String data) {
    outPut = data.substring(0, 3);
    return outPut;
  }
}
