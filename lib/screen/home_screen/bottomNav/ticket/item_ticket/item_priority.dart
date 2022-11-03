import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';

class ItemPriority extends StatefulWidget {
  ItemPriority({Key? key, required this.selectedRadioPriority})
      : super(key: key);

  String? selectedRadioPriority;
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
      if (widget.selectedRadioPriority == '0')
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
          ),
        )
      else if (widget.selectedRadioPriority == '4')
        item(value: 'Low', color: '#9715E7'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '3')
        item(value: 'Normal', color: '#65CC14'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '2')
        item(value: 'High', color: '#C8342A'.ConvertHextoColor())
      else if (widget.selectedRadioPriority == '1')
        item(value: 'Urgent', color: '#F83636'.ConvertHextoColor())
      else
        item(value: widget.selectedRadioPriority ?? "0", color: Colors.pink)
    ]);
  }

  Widget item({required String value, required Color? color}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15.0)),
        color: color,
      ),
      child: Text(
        value.toString(),
        style: TextStyle(color: Colors.white),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
    );
  }
}
