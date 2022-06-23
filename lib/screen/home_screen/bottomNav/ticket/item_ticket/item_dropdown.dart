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
      padding: EdgeInsets.only(top: 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              underline: SizedBox(),
              iconSize: 0.0,
              value: widget.value,
              items: <DropdownMenuItem<String>>[
                DropdownMenuItem(
                  child: Text(
                    '${widget.value}',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
                  ),
                  value: widget.value,
                ),
                DropdownMenuItem(
                    child: Text('Phiếu theo tháng '),
                    value: 'Phiếu theo tháng'),
                DropdownMenuItem(
                    child: Text('Phiếu theo năm '), value: 'Phiếu theo năm'),
              ],
              onChanged: (value) {
                setState(() {});
              },
            ),
          ), 
        ],
      ),
    );
  }
}
