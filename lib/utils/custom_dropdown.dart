import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class CustomDropDown extends StatefulWidget {
  CustomDropDown({super.key, this.items = const [], this.isExpanded = false, this.hint, this.data, this.height = 55.0, this.onBackSelected});
  List<String> items;
  Function(String)? onBackSelected;
  String? data;
  bool isExpanded;
  double height;
  String? hint;
  @override
  State<CustomDropDown> createState() => _CustomDropDownState();
}

class _CustomDropDownState extends State<CustomDropDown> {
  @override // Icon(Icons.calendar_month),
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _buildDropdown());
  }

  _buildDropdown() {
    var colorChat = widget.hint == 'All Chat';
    var border =
        BoxDecoration(border: Border.all(width: 0.5, color: colorChat ? Colors.white : Colors.grey), borderRadius: BorderRadius.circular(10));
    return DropdownButton2(
      buttonPadding: const EdgeInsets.only(left: 6.0),
      buttonHeight: widget.isExpanded ? widget.height : 35.0,
      itemPadding: const EdgeInsets.only(left: 12),
      isDense: true,
      isExpanded: widget.isExpanded ? true : false,
      underline: const SizedBox(),
      buttonDecoration: border,
      value: widget.data,
      dropdownDecoration: border,
      hint: Text(widget.hint ?? widget.items.first, style: TextStyle(fontSize: 14.0, color: colorChat ? Colors.white : Colors.grey)),
      icon: Icon(Icons.arrow_drop_down, color: colorChat ? Colors.white : Colors.grey),
      itemHeight: 30,
      items: widget.items.map((String items) {
        return DropdownMenuItem(value: items, child: Text(items, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)));
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          widget.data = newValue!;
          widget.onBackSelected!(widget.data!);
        });
      },
    );
  }
}
