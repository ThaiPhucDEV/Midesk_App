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
      if (widget.selectedRadioStatus == 'New') ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('New'),
          color: Colors.cyan,
        )
      ] else if (widget.selectedRadioStatus == 'New') ...[
        Container(
          child: Text('New'),
          color: Colors.cyan,
          padding: const EdgeInsets.all(3.0),
        )
      ] else if (widget.selectedRadioStatus == 'Open') ...[
        Container(
          child: Text('Open'),
          color: Colors.greenAccent,
          padding: const EdgeInsets.all(3.0),
        )
      ] else if (widget.selectedRadioStatus == 'Pending') ...[
        Container(
          child: Text('Pending'),
          color: Colors.blueAccent,
          padding: const EdgeInsets.all(3.0),
        )
      ] else if (widget.selectedRadioStatus == 'Done') ...[
        Container(
          child: Text('Done'),
          color: Colors.pinkAccent,
          padding: const EdgeInsets.all(3.0),
        )
      ]
    ]);
  }
}
