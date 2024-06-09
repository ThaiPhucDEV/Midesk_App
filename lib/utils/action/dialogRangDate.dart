import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../accessories/style/HexColor.dart';
import '../customeRangePicker.dart';

class DialogRangeDate {
  DateTime? end;
  DateTime? start;
  // String? timeStart;
  // String? timeEnd;
  String? selectedDate;
  Function(String)? handle;
  DialogRangeDate({this.handle, this.end, this.start, this.selectedDate});
  void showDialogRangePicker(BuildContext context, StateSetter setState) {
    final format = DateFormat('dd/MM/yyyy');
    showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime.now().subtract(const Duration(days: 1000)),
      maximumDate: DateTime.now().add(const Duration(days: 1130)),
      endDate: end,
      startDate: start,
      backgroundColor: Colors.white,
      primaryColor: kThemeApp,
      onApplyClick: (start, end) async {
        setState(() {
          selectedDate = "${format.format(start)}-${format.format(end)}";
        });
        if (handle != null) {
          handle!(selectedDate ?? "");
        }
      },
      onCancelClick: () {
        setState(() {
          end = null;
          start = null;
        });
      },
    );
  }
}
