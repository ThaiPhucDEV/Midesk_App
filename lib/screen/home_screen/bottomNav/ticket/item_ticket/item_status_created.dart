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
      if (widget.selectedRadioStatus == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Mới'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 1) ...[
        Container(
          child: Text('Mới'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 2) ...[
        Container(
          child: Text('Mở'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 3) ...[
        Container(
          child: Text('Chờ'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 4) ...[
        Container(
          child: Text('Xong'),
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
