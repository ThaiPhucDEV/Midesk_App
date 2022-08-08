import 'package:flutter/material.dart';
import 'package:midesk/appdata/HexColor.dart';

class ItemStatusCreated extends StatefulWidget {
  ItemStatusCreated({Key? key, required this.selectedRadioStatus})
      : super(key: key);
  Object? selectedRadioStatus;
  @override
  State<ItemStatusCreated> createState() => _ItemStatusCreatedState();
}

class _ItemStatusCreatedState extends State<ItemStatusCreated> {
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
        Container(
          padding: EdgeInsets.symmetric(
            vertical: 15.0,
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            decoration: BoxDecoration(
                border: Border.all(width: 0.5, color: Colors.grey[350]!)),
          ),
        )
      ] else if (widget.selectedRadioStatus == 'New') ...[
        item(value: 'New', color: '#B9B811'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'Open') ...[
        item(value: 'Open', color: '#C80000'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'Pending') ...[
        item(value: 'Pending', color: '#15BDE9'.ConvertHextoColor())
      ] else ...[
        item(value: 'Solved', color: Colors.grey)
      ]
    ]);
  }

  item({required String value, required Color? color}) {
    return Container(
      padding: const EdgeInsets.all(3.0),
      child: Text(value.toString(), style: TextStyle(color: Colors.white)),
      color: color,
    );
  }
}
