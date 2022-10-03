import 'package:intl/intl.dart';

class FormatTime {
  String formatTime({DateTime? time}) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy - HH:mm').format(time);
      return dateString;
    }
    return 'n/a';
  }

  convertTime(int date) {
    var dates = DateTime.fromMillisecondsSinceEpoch(date * 1000);
    var kq = formatTime(time: dates);
    return kq;
  }
}
