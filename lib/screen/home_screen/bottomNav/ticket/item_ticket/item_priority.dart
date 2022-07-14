import 'package:flutter/material.dart';
import 'package:midesk/appdata/HexColor.dart';

class ItemPriority extends StatefulWidget {
  ItemPriority({Key? key, required this.selectedRadioPriority})
      : super(key: key);

  Object? selectedRadioPriority;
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
    return Column(children: [
      if (widget.selectedRadioPriority == '-') ...[
        Text('-')
      ] else if (widget.selectedRadioPriority == 'Low') ...[
        item(value: 'Low', color: '#754CCE'.ConvertHextoColor())
      ] else if (widget.selectedRadioPriority == 'Normal') ...[
        item(value: 'Normal', color: '#4CCE66'.ConvertHextoColor())
      ] else if (widget.selectedRadioPriority == 'High') ...[
        item(value: 'High', color: '#CE4C4C'.ConvertHextoColor())
      ] else if (widget.selectedRadioPriority == 'Urgent') ...[
        item(value: 'Urgent', color: '#FF0000'.ConvertHextoColor())
      ]
    ]);
  }

  Widget item({required String value, required Color? color}) {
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
