import 'package:flutter/material.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/show_hide_info.dart';
import '../../../../../service/libs/auths/authorize.dart';
import '../../../../../utils/date_common.dart';

class ItemContact extends StatelessWidget {
  String email;
  String name;
  String phone;
  int date;
  bool isSelected;

  ItemContact({Key? key, required this.email, this.isSelected = false, required this.name, required this.date, required this.phone})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    String date1 = DateCommon.convertTimeToDMY(date);
    // String date2 = DateCommon.formatTime(date).substring(3);
    // String dataDate = DateMonthLanguage.getTitle(
    // TranslateMinHours.getMonth(DateCommon.formatTime(date)));
    ContactHide data = Authorize().hideInformation('config_hide'); //['config_hide']['contact']['phone']['start'] as int;

    if (data.phone != const DataReplace.empty() && phone != 'No phone') {
      phone = phone.replaceRange(data.phone.start, phone.length - 2, '*' * (phone.length - 4));
    }
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.55),
        child: Column(children: [
          Row(children: [
            Expanded(
                flex: 1,
                child: isSelected
                    ? const CircleAvatar(backgroundColor: Colors.blue, child: ClipOval(child: Icon(Icons.check, color: Colors.white)))
                    : CircleAvatar(child: ClipOval(child: Image.asset('assets/images/userunknow.png')))),
            Expanded(
                flex: 5,
                child: Container(
                    padding: const EdgeInsets.only(left: 10.0, right: 6.0),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(ShowHideInfo.maskPhoneNumber(name), style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(email == "" ? translation(context).noEmail : ShowHideInfo.maskEmail(email),
                          style: const TextStyle(color: Colors.grey, fontSize: 13.0)),

                      // authPermission.IsView('hide_phone')
                      //     ? Text(phone == "No phone" ? translation(context).noPhone : showPhone,
                      //         style: const TextStyle(color: Colors.grey, fontSize: 13.0), maxLines: 1)
                      Text(phone == "No phone" ? translation(context).noPhone : phone,
                          style: const TextStyle(color: Colors.grey, fontSize: 13.0), maxLines: 1)
                    ]))),
            Text(date1, textAlign: TextAlign.end, style: const TextStyle(color: Colors.grey))
          ])
        ]));
  }
}
