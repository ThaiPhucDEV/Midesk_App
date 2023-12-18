import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';

import '../../../../../utils/funtion_common.dart';
import '../screen/screen_newTicket.dart';

class ItemPriority extends StatefulWidget {
  ItemPriority({Key? key, required this.selectedRadioPriority})
      : super(key: key);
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
    if (widget.selectedRadioPriority == '0') {
      return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
            textAlign: TextAlign.center,
          ));
    } else if (widget.selectedRadioPriority == '4') {
      return item(value: 'Low', color: kLowPriority);
    } else if (widget.selectedRadioPriority == '3') {
      return item(value: 'Normal', color: kNormalPriority);
    } else if (widget.selectedRadioPriority == '2') {
      return item(value: 'High', color: kHighPriority);
    } else if (widget.selectedRadioPriority == '1') {
      return item(value: 'Urgent', color: kUrgentPriority);
    } else {
      return item(
          value: widget.selectedRadioPriority ?? '0', color: kUrgentPriority);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
        decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(15.0))),
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                FunctionCommon.titlePriority(value),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: textMiniSmall),
              ),
              const Icon(Icons.highlight_remove_sharp,
                  color: kWhiteColor, size: 14.0)
            ])));
  }
}
