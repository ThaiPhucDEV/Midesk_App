import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/datemonth_language.dart';

import '../../../../../libs/auths/authorize.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/date_common.dart';

class ItemContact extends StatelessWidget {
  String email;
  String name;
  String phone;
  int date;

  ItemContact({Key? key, required this.email, required this.name, required this.date, required this.phone}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String date1 = DateCommon.formatTime(date);
    final authPermission = Authorize();
    authPermission.init(locator.get<UserLocator>().getUserMap());
    // String date2 = DateCommon.formatTime(date).substring(3);
    // String dataDate = DateMonthLanguage.getTitle(
    // TranslateMinHours.getMonth(DateCommon.formatTime(date)));
    String showPhone = '';
    if (phone.length <= 8) {
      showPhone = phone;
    } else {
      String newPhone = phone.substring(3, 7);
      showPhone = phone.replaceAll(newPhone, '****');
    }
    //
    String? showEmail;
    if (email == '') {
      showEmail = '';
    } else if (name.length <= 13) {
      String value = name.substring(1, 2);
      showEmail = name.replaceAll(value, '****');
    } else {
      String value = name.substring(2, 5);
      showEmail = name.replaceAll(value, '****');
    }
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.55),
        child: Column(children: [
          Row(children: [
            Expanded(
                flex: 1,
                child: CircleAvatar(
                  child: ClipOval(child: Image.asset('assets/images/userunknow.png')),
                )),
            Expanded(
                flex: 5,
                child: Container(
                    padding: const EdgeInsets.only(left: 10.0, right: 6.0),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      authPermission.IsView('hide_contact')
                          ? Text(
                              email == "" ? translation(context).noEmail : showEmail,
                              style: const TextStyle(color: Colors.grey, fontSize: 13.0),
                            )
                          : Text(
                              email == "" ? translation(context).noEmail : email,
                              style: const TextStyle(color: Colors.grey, fontSize: 13.0),
                            ),
                      authPermission.IsView('hide_phone')
                          ? Text(phone == "No phone" ? translation(context).noPhone : showPhone,
                              style: const TextStyle(color: Colors.grey, fontSize: 13.0), maxLines: 1)
                          : Text(phone == "No phone" ? translation(context).noPhone : phone,
                              style: const TextStyle(color: Colors.grey, fontSize: 13.0), maxLines: 1)
                    ]))),
            Text(date1, textAlign: TextAlign.end, style: const TextStyle(color: Colors.grey))
          ])
        ]));
  }
}
