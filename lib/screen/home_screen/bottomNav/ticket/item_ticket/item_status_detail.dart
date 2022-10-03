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
    return Column(children: [
      if (widget.selectedRadioStatus == '-') ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
          ),
        )
      ] else if (widget.selectedRadioStatus == 'new') ...[
        item(value: 'New', color: '#B9B811'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'open') ...[
        item(value: 'Open', color: '#C80000'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'pending') ...[
        item(value: 'Pending', color: '#15BDE9'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'solved') ...[
        item(value: 'Solved', color: Colors.grey)
      ] else ...[
        item(value: widget.selectedRadioStatus.toString(), color: Colors.amber)
      ]
    ]);
  }

  Widget item({required String value, required Color color}) {
    return Container(
      child: Text(
        value.toString(),
        style: TextStyle(color: Colors.white, fontSize: textSmall),
      ),
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
    );
  }
}
