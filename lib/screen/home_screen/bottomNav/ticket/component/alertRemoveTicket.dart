import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../accessories/style/HexColor.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';

class DialogAlertRemoveTicket extends StatelessWidget {
  const DialogAlertRemoveTicket({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      title: const Row(children: [
        Icon(FontAwesomeIcons.trash, color: Colors.red, size: 14.0),
        SizedBox(width: 5.0),
        Text('Delete Ticket', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold))
      ]),
      content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text('Ticket này đã được xoá từ thiết bị khác'), Text('Xin vui lòng cập nhật lại')]),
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
