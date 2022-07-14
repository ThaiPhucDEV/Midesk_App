import 'package:flutter/material.dart';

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
      if (widget.selectedRadioPriority == 0) ...[
        item(value: 'Low', color: Colors.pinkAccent)
      ] else if (widget.selectedRadioPriority == 1) ...[
        item(value: 'Low', color: Colors.red)
      ] else if (widget.selectedRadioPriority == 2) ...[
        item(value: 'Normal', color: Colors.red)
      ] else if (widget.selectedRadioPriority == 3) ...[
        item(value: 'Hight', color: Colors.red)
      ] else if (widget.selectedRadioPriority == 4) ...[
        item(value: 'Urgent', color: Colors.red)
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
      padding: const EdgeInsets.all(3.0),
    );
  }
}
