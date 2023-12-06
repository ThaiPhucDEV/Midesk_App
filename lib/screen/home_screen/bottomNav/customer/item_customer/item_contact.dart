import 'package:flutter/material.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/datemonth_language.dart';

import '../../../../../utils/date_common.dart';

class ItemContact extends StatelessWidget {
  String email;
  String name;
  String phone;
  int date;
  ItemContact(
      {Key? key,
      required this.email,
      required this.name,
      required this.date,
      required this.phone})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    String date2 = DateCommon.formatTime(date).substring(3);
    String dataDate = DateMonthLanguage.getTitle(
        TranslateMinHours.getMonth(DateCommon.formatTime(date)));
    return Container(
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.55),
        child: Column(children: [
          Row(children: [
            Expanded(
                flex: 1,
                child: CircleAvatar(
                    child: ClipOval(
                        child: Image.asset('assets/images/userunknow.png')))),
            Expanded(
                flex: 5,
                child: Container(
                    padding: const EdgeInsets.only(left: 10.0, right: 6.0),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            email == "" ? translation(context).noEmail : email,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13.0),
                          ),
                          Text(
                              phone == "No phone"
                                  ? translation(context).noPhone
                                  : phone,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13.0),
                              maxLines: 1)
                        ]))),
            Expanded(
                flex: dataDate.length + date2.length > 16 ? 2 : 0,
                child: Text(dataDate + date2,
                    textAlign: TextAlign.end,
                    style: const TextStyle(color: Colors.grey)))
          ])
        ]));
  }
}
