import 'package:intl/intl.dart';

class DateCommon {
  static String getVerboseDateTimeRepresentation(int timestamp) {
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    DateTime now = DateTime.now().toLocal();

    DateTime localDateTime = date.toLocal();

    if (localDateTime.difference(now).inDays == 0) {
      var differenceInHours = localDateTime.difference(now).inHours.abs();
      var differenceInMins = localDateTime.difference(now).inMinutes.abs();

      if (differenceInHours > 0) {
        return '$differenceInHours hours';
      } else if (differenceInMins > 2) {
        return '$differenceInMins mins ago';
      } else {
        return 'Just now';
      }
    }

    String roughTimeString = DateFormat('jm').format(date);

    if (localDateTime.day == now.day && localDateTime.month == now.month && localDateTime.year == now.year) {
      return roughTimeString;
    }

    DateTime yesterday = now.subtract(const Duration(days: 1));

    if (localDateTime.day == yesterday.day && localDateTime.month == now.month && localDateTime.year == now.year) {
      return 'Yesterday';
    }

    if (now.difference(localDateTime).inDays < 4) {
      String weekday = DateFormat(
        'EEEE',
      ).format(localDateTime);

      //return '$weekday, $roughTimeString';
      return weekday;
    }

    //return '${DateFormat('yMd').format(date)}, $roughTimeString';
    return DateFormat('dd/MM').format(date);
  }

  static String dateConverter(String myDate) {
    String date;
    DateTime convertedDate = DateFormat("DD/MM/YYYY").parse(myDate.toString());
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    final dateToCheck = convertedDate;
    final checkDate = DateTime(dateToCheck.year, dateToCheck.month, dateToCheck.day);
    if (checkDate == today) {
      date = "Today";
    } else if (checkDate == yesterday) {
      date = "Yesterday";
    } else if (checkDate == tomorrow) {
      date = "Tomorrow";
    } else {
      date = myDate;
    }
    return date;
  }

  static String readTimestamp(int timestamp) {
    var now = DateTime.now();
    var format = DateFormat('MMM-d');
    // var format = DateFormat('HH:mm a');
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    var diff = date.difference(now);
    var time = '';

    if (diff.inSeconds <= 0 ||
        diff.inSeconds > 0 && diff.inMinutes == 0 ||
        diff.inMinutes > 0 && diff.inHours == 0 ||
        diff.inHours > 0 && diff.inDays == 0) {
      time = format.format(date);
    } else {
      if (diff.inDays == 1) {
        time = diff.inDays.toString() + 'DAY AGO';
      } else {
        time = diff.inDays.toString() + 'DAYS AGO';
      }
    }
    return time;
  }

  static String readTimestampToDate(int timestamp) {
    var now = DateTime.now();
    var format = DateFormat('dd/MM/yyyy HH:mm ');
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    var diff = date.difference(now);
    var time = '';

    if (diff.inSeconds <= 0 ||
        diff.inSeconds > 0 && diff.inMinutes == 0 ||
        diff.inMinutes > 0 && diff.inHours == 0 ||
        diff.inHours > 0 && diff.inDays == 0) {
      time = format.format(date);
    } else {
      if (diff.inDays == 1) {
        time = diff.inDays.toString() + 'DAY AGO';
      } else {
        time = diff.inDays.toString() + 'DAYS AGO';
      }
    }

    return time;
  }

  static String formatTime(int time) {
    var dateString = DateTime.fromMillisecondsSinceEpoch(time * 1000);
    return DateFormat.yMMMd().format(dateString);
  }

  static String readTimestampToHumanDate(int timestamp) {
    var now = DateTime.now();
    var format = DateFormat('HH:mm a');
    var date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    var diff = now.difference(date);
    var time = '';

    if (diff.inSeconds <= 0 ||
        diff.inSeconds > 0 && diff.inMinutes == 0 ||
        diff.inMinutes > 0 && diff.inHours == 0 ||
        diff.inHours > 0 && diff.inDays == 0) {
      time = format.format(date);
    } else {
      time = diff.inDays.toString();
    }

    return time;
  }

  static String convertTimeStampToHumanDate(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('dd/MM/yyyy HH:mm').format(dateToTimeStamp);
  }

  static String convertTimeStampToDMHM(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('dd/MM HH:mm a').format(dateToTimeStamp);
  }

  static String convertTimeStampDateHours(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('dd/MM/yyyy - HH:mm').format(dateToTimeStamp);
  }

  static String convertDMYHm(String timeStamp) {
    var dateToTimeStamp = DateTime.parse(timeStamp);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateToTimeStamp);
  }

  static dateTime(int data) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(data * 1000);
    String formattedDate = DateFormat('HH:mm:ss d/M/yyyy').format(date);
    return formattedDate;
  }

  static String convertTimeStampToDay(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('dd').format(dateToTimeStamp);
  }

  static String convertTimeStampToMonth(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('MM').format(dateToTimeStamp);
  }

  static String convertTimeStampToYears(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('yyyy').format(dateToTimeStamp);
  }

  static String convertTimeToDMY(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return DateFormat('dd MMM yyyy').format(dateToTimeStamp);
  }
}
