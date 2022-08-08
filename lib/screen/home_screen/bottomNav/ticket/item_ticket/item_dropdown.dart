import 'package:flutter/material.dart';

class Item_DropDown extends StatefulWidget {
  Item_DropDown({
    Key? key,
    required this.value,
  }) : super(key: key);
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
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DropdownButton<String>(
            underline: const SizedBox(),
            iconSize: 0.0,
            value: widget.value,
            items: <String>[
              'Unassigned tickets',
              'All unsolved tickets(3)',
              'Pending tickets(2)',
              'Recently solved tickets',
              'All Ticket',
              'Your unsolved tickets'
            ].map((String value) {
              return DropdownMenuItem<String>(
                  value: value,
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ));
            }).toList(),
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
