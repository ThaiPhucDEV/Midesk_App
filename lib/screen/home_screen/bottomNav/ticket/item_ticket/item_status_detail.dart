import 'package:flutter/material.dart';

class ItemStatusDetail extends StatefulWidget {
  ItemStatusDetail({Key? key, required this.selectedRadioStatus}) : super(key: key);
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
      if (widget.selectedRadioStatus == 'Mới') ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Mới'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Mới') ...[
        Container(
          child: Text('Mới'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Mở') ...[
        Container(
          child: Text('Mở'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Chờ') ...[
        Container(
          child: Text('Chờ'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (widget.selectedRadioStatus == 'Xong') ...[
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
