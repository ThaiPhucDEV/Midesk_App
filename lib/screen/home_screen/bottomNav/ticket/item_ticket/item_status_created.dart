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
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'New') ...[
        Container(
          child: Text('New'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Open') ...[
        Container(
          child: Text('Open'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Wait') ...[
        Container(
          child: Text('Wait'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Done') ...[
        Container(
          child: Text('Done'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.pinkAccent,
          ),
        )
      ]
    ]);
  }
}
