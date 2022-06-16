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
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Low'),
        )
      ] else if (widget.selectedRadioPriority == 1) ...[
        Text('Low')
      ] else if (widget.selectedRadioPriority == 2) ...[
        Text('Normal')
      ] else if (widget.selectedRadioPriority == 3) ...[
        Text('Hight')
      ] else if (widget.selectedRadioPriority == 4) ...[
        Text('Urgent')
      ]
    ]);
  }
}
