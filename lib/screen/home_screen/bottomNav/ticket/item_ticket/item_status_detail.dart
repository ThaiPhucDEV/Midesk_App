import 'package:flutter/material.dart';
import 'package:midesk/appdata/HexColor.dart';

class ItemStatusDetail extends StatefulWidget {
  ItemStatusDetail({Key? key, required this.selectedRadioStatus})
      : super(key: key);
  Object? selectedRadioStatus;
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
      ] else if (widget.selectedRadioStatus == 'New') ...[
        item(value: 'New', color: '#B9B811'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'Open') ...[
        item(value: 'Open', color: '#C80000'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'Pending') ...[
        item(value: 'Pending', color: '#15BDE9'.ConvertHextoColor())
      ] else if (widget.selectedRadioStatus == 'Solved') ...[
        item(value: 'Solved', color: Colors.grey)
      ]
    ]);
  }

  Widget item({required String value, required Color color}) {
    return Container(
      child: Text(
        value.toString(),
        style: TextStyle(color: Colors.white),
      ),
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
    );
  }
}
