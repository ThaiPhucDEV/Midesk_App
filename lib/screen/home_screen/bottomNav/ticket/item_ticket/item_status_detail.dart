import 'package:flutter/material.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/accessories/size/size.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';

import '../../../../../utils/funtion_common.dart';

class ItemStatusDetail extends StatefulWidget {
  ItemStatusDetail({Key? key, required this.selectedRadioStatus}) : super(key: key);
  dynamic selectedRadioStatus;
  @override
  State<ItemStatusDetail> createState() => _ItemStatusDetailState();
}

class _ItemStatusDetailState extends State<ItemStatusDetail> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    widget.selectedRadioStatus;
  }

  @override
  Widget build(BuildContext context) {
    String input = widget.selectedRadioStatus;
    if (input == '-') {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(
          '-',
        ),
      );
    } else if (input == 'New' || input == 'new') {
      return item(value: 'New', color: kNewStatus);
    } else if (input == 'Open' || input == 'open') {
      return item(value: 'Open', color: kOpenStatus);
    } else if (input == 'Pending' || input == 'pending') {
      return item(value: 'Pending', color: kPendingStatus);
    } else if (input == 'solved' || input == "Solved") {
      return item(value: 'Solved', color: kSolvedStatus);
    } else if (input == 'Closed' || input == 'closed') {
      return item(value: 'Closed', color: kSolvedStatus);
    } else {
      return item(value: input, color: kSolvedStatus);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
        decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.all(Radius.circular(15.0))),
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2.5),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Row(children: [
              Text('${FunctionCommon.titleStatus(value)}\t',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: textMiniSmall)),
              Icon(Icons.highlight_remove_sharp, size: 14.0, color: kWhiteColor)
            ])));
  }
}
