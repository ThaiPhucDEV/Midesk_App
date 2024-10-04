import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';

import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';

class DialogAlertRemoveTicket extends StatelessWidget {
  const DialogAlertRemoveTicket({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      title: Row(children: [
        const Icon(FontAwesomeIcons.trash, color: Colors.red, size: 14.0),
        const SizedBox(width: 5.0),
        Text(translation(context).alertDeletedTicket, style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold)),
      ]),
      content: Text(translation(context).alertUpdateTicket),
      actions: [
        TextButton(
            child: const Text("OK"),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              locator.get<UserLocator>().setRemoveRestore = RemoveRestore.removed;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  backgroundColor: kThemeApp,
                  width: 200,
                  content: Text(AppString.textDeleteSuccess, textAlign: TextAlign.center),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20.0)))));
            }),
      ],
    );
  }
}
