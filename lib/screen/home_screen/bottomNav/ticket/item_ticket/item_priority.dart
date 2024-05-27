import 'package:flutter/material.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/accessories/size/size.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

import '../../../../../utils/funtion_common.dart';
import '../screen/screen_newTicket.dart';

class ItemPriority extends StatefulWidget {
  ItemPriority({Key? key, required this.selectedRadioPriority}) : super(key: key);
  dynamic selectedRadioPriority;
  @override
  State<ItemPriority> createState() => _ItemPriorityState();
}

class _ItemPriorityState extends State<ItemPriority> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    widget.selectedRadioPriority;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selectedRadioPriority == '0' || widget.selectedRadioPriority == '-1') {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3.0),
          // child: Text(translation(context).add, textAlign: TextAlign.center, style: const TextStyle(color: kBlueColor)));
          child: SizedBox());
    } else if (widget.selectedRadioPriority == '4') {
      return item(value: 'Low', color: kLowPriority);
    } else if (widget.selectedRadioPriority == '3') {
      return item(value: 'Normal', color: kNormalPriority);
    } else if (widget.selectedRadioPriority == '2') {
      return item(value: 'High', color: kHighPriority);
    } else if (widget.selectedRadioPriority == '1') {
      return item(value: 'Urgent', color: kUrgentPriority);
    } else {
      return item(value: widget.selectedRadioPriority ?? '0', color: kUrgentPriority);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(15.0)),
            border: Border.all(color: FunctionCommon().colorPriotiry(value))),
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1.0),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                "${FunctionCommon.titlePriority(value)}\t",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: textMiniSmall, color: color, fontWeight: FontWeight.bold),
              ),
              Icon(Icons.highlight_remove_sharp, size: 16.0, color: kBlackColor.withOpacity(0.4))
            ])));
  }
}
