import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';

class ItemStatusDetail extends StatefulWidget {
  ItemStatusDetail({Key? key, required this.selectedRadioStatus})
      : super(key: key);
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
    if (widget.selectedRadioStatus == '-') {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(
          '-',
        ),
      );
    } else if (widget.selectedRadioStatus == 'New') {
      return item(value: 'New', color: kNewStatus);
    } else if (widget.selectedRadioStatus == 'Open') {
      return item(value: 'Open', color: kOpenStatus);
    } else if (widget.selectedRadioStatus == 'Pending') {
      return item(value: 'Pending', color: kPendingStatus);
    } else if (widget.selectedRadioStatus == 'Solved') {
      return item(value: 'Solved', color: kSolvedStatus);
    } else {
      return item(
          value: widget.selectedRadioStatus.toString(), color: Colors.blue);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
      decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(15.0))),
      child: Text(
        value.toString(),
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: textMiniSmall),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
    );
  }
}
