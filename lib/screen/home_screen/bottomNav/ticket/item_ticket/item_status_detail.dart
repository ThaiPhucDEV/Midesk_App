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
      return item(value: 'New', color: '#B9B811'.ConvertHextoColor());
    } else if (widget.selectedRadioStatus == 'Open') {
      return item(value: 'Open', color: '#C80000'.ConvertHextoColor());
    } else if (widget.selectedRadioStatus == 'Pending') {
      return item(value: 'Pending', color: '#15BDE9'.ConvertHextoColor());
    } else if (widget.selectedRadioStatus == 'Solved') {
      return item(value: 'Solved', color: Colors.grey);
    } else {
      return item(
          value: widget.selectedRadioStatus.toString(), color: Colors.blue);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
      decoration: BoxDecoration(
          color: color, borderRadius: const BorderRadius.all(Radius.circular(15.0))),
      child: Text(
        value.toString(),
        style: TextStyle(color: Colors.white, fontSize: textSmall),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
    );
  }
}
