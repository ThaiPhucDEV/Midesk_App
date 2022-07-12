import 'package:flutter/material.dart';

class Item_DropDown extends StatefulWidget {
  Item_DropDown({Key? key, required this.value}) : super(key: key);
  String value;

  @override
  State<Item_DropDown> createState() => _Item_DropDownState();
}

class _Item_DropDownState extends State<Item_DropDown> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DropdownButton<String>(
            underline: const SizedBox(),
            iconSize: 0.0,
            value: widget.value,
            items: <String>[
              'Unassigned tickets(2)',
              'All unsolved tickets(3)',
              'Pending tickets(2)',
              'Recently solved tickets',
              'All Ticket',
              'Your unsolved tickets'
            ].map((String value) {
              return DropdownMenuItem<String>(
                  value: value,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(10.0, 0, 0, 0),
                    child: Text(value,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center),
                  ));
            }).toList(),
            // items: <DropdownMenuItem<String>>[
            //   // List Item
            //   DropdownMenuItem(
            //     child: Text(
            //       '${widget.value}',
            //       style:
            //           const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
            //     ),
            //     value: widget.value,
            //   ),
            //   const DropdownMenuItem(
            //       child: Text('Phiếu theo tháng '),
            //       value: 'Phiếu theo tháng'),
            //   const DropdownMenuItem(
            //       child: Text('Phiếu theo năm '), value: 'Phiếu theo năm'),
            // ],
            onChanged: (value) {
              setState(() {
                value = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
