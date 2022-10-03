import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';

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
    return Column(children: [
      if (widget.selectedRadioPriority == '0') ...[
        Container(
            child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
          ),
        )
            // width: MediaQuery.of(context).size.width * 0.9,
            // decoration: BoxDecoration(
            //     border: Border.all(width: 0.5, color: Colors.grey[350]!)),
            )
      ] else if (widget.selectedRadioPriority == '1')
        item(value: 'Low', color: '#9715E7'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '2')
        item(value: 'Normal', color: '#65CC14'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '3')
        item(value: 'High', color: '#C8342A'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '4')
        item(value: 'Urgent', color: '#F83636'.ConvertHextoColor())
      else
        item(value: widget.selectedRadioPriority, color: Colors.green)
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
