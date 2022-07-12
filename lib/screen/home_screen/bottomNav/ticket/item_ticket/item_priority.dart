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
      if (widget.selectedRadioPriority == '-') ...[
        item(value: '-', color: null)
      ] else if (widget.selectedRadioPriority == 'Low') ...[
        item(value: 'Low', color: Colors.red)
      ] else if (widget.selectedRadioPriority == 'Normal') ...[
        item(value: 'Normal', color: Color.fromARGB(255, 195, 171, 169))
      ] else if (widget.selectedRadioPriority == 'High') ...[
        item(value: 'High', color: Color.fromARGB(255, 86, 87, 175))
      ] else if (widget.selectedRadioPriority == 'Urgent') ...[
        item(value: 'Urgent', color: Color.fromARGB(255, 198, 151, 201))
      ]
    ]);
  }

  Widget item({required String value, required Color? color}) {
    return Container(
      child: Text(
        value.toString(),
      ),
      color: color,
      padding: const EdgeInsets.all(3.0),
    );
  }
}
