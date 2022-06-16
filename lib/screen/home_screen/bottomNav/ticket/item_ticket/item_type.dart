import 'package:flutter/material.dart';

class ItemType extends StatefulWidget {
  ItemType({Key? key, required this.selectedRadioType}) : super(key: key);

  Object? selectedRadioType;
  @override
  State<ItemType> createState() => _ItemTypeState();
}

class _ItemTypeState extends State<ItemType> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    widget.selectedRadioType = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (widget.selectedRadioType == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Question'),
        )
      ] else if (widget.selectedRadioType == 1) ...[
        Text('Question')
      ] else if (widget.selectedRadioType == 2) ...[
        Text('Incident')
      ] else if (widget.selectedRadioType == 3) ...[
        Text('Problem')
      ] else if (widget.selectedRadioType == 4) ...[
        Text('Task')
      ]
    ]);
  }
}
