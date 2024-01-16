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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20.0),
          Container(
              padding: EdgeInsets.only(left: 25.0),
              alignment: Alignment.centerLeft,
              child: const Row(
                children: [
                  Icon(FontAwesomeIcons.trash, color: Colors.red, size: 14.0),
                  SizedBox(width: 5.0),
                  Text('Delete Ticket', style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold)),
                ],
              )),
          const SizedBox(height: 20.0),
          const Text('Ticket này đã được xoá từ thiết bị khác'),
          const SizedBox(height: 4.0),
          const Text('Xin vui lòng cập nhật lại'),
          const SizedBox(height: 10.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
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
              // TextButton(child: Text("Cancel"), onPressed: () {}),
              const SizedBox(width: 15.0)
            ],
          ),
          const SizedBox(height: 5.0),
        ],
      ),
    );
  }
}
