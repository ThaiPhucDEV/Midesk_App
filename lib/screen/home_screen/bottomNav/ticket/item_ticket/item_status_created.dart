import 'package:flutter/material.dart';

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
        item(value: '-', color: null)
      ] else if (widget.selectedRadioStatus == 'New') ...[
        item(value: 'New', color: Colors.cyan)
      ] else if (widget.selectedRadioStatus == 'Open') ...[
        item(value: 'Open', color: Colors.greenAccent)
      ] else if (widget.selectedRadioStatus == 'Pending') ...[
        item(value: 'Pending', color: Colors.blueAccent)
      ] else if (widget.selectedRadioStatus == 'Done') ...[
        item(value: 'Done', color: Colors.pinkAccent)
      ]
    ]);
  }

  item({required String value, required Color? color}) {
    return Container(
      padding: const EdgeInsets.all(3.0),
      child: Text(
        value.toString(),
      ),
      color: color,
    );
  }
}
