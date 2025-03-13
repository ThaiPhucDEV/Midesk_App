import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

import '../theme/image.dart';

class CustomDropDown extends StatefulWidget {
  CustomDropDown(
      {super.key,
      this.items = const [],
      this.customize = false,
      this.colorBorder,
      this.isExpanded = false,
      this.hint,
      this.data,
      this.height = 55.0,
      this.onSelected});
  List<String> items;
  Function(String)? onSelected;
  String? data;
  bool isExpanded;
  double height;
  String? hint;
  Color? colorBorder;
  bool? customize;
  @override
  State<CustomDropDown> createState() => _CustomDropDownState();
}

class _CustomDropDownState extends State<CustomDropDown> {
  @override // Icon(Icons.calendar_month),
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _buildDropdown());
  }

  //get icon by title
  Widget showIconByTitle(String title, {bool isAppbar = false}) {
    switch (title) {
      case 'Facebook':
        return const Icon(Icons.facebook, color: Color.fromARGB(255, 4, 73, 129), size: 18.0);
      case 'Zalo':
        return Image.asset(iconZalo, height: 18.0, width: 18.0);
      case 'LiveChat':
        return SvgPicture.asset('assets/icon/livechat.svg', color: isAppbar ? Colors.white : '00CEFF'.HexToColor(), height: 18.0, width: 18.0);
      case 'Solved':
        return Icon(Icons.check, color: isAppbar ? Colors.white : Colors.black, size: 18.0);
      default:
        return Icon(Icons.list, color: isAppbar ? Colors.white : Colors.black, size: 18.0);
    }
  }

  _buildDropdown() {
    // var colorChat = widget.hint == 'All Chat';
    var border = BoxDecoration(border: Border.all(width: 0.2, color: widget.colorBorder ?? Colors.grey), borderRadius: BorderRadius.circular(10));
    return DropdownButton2(
      // scrollbarRadius: const Radius.circular(40),
      // buttonPadding: const EdgeInsets.only(left: 6.0),
      // buttonHeight: widget.isExpanded ? widget.height : 35.0,
      // itemPadding: const EdgeInsets.only(left: 12),
      isDense: true, dropdownStyleData: DropdownStyleData(decoration: border),
      isExpanded: widget.isExpanded ? true : false,
      underline: const SizedBox(),
      // selectedItemHighlightColor: Colors.grey.shade200,
      // buttonDecoration: border,
      value: widget.data,
      buttonStyleData: ButtonStyleData(
        decoration: border,
        height: widget.customize! ? 40 : 40,
      ),
      customButton: widget.customize!
          ? Container(
              height: 40.0,
              width: 200.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12), color: Colors.transparent, border: Border.all(width: 1, color: Colors.white)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                showIconByTitle(widget.data ?? widget.hint!, isAppbar: true),
                const SizedBox(width: 5),
                Text(widget.data ?? widget.hint!, style: const TextStyle(color: Colors.white)),
                const SizedBox(width: 4.0),
                const Icon(Icons.arrow_drop_down, color: Colors.white)
              ]))
          : null,
      // dropdownDecoration: border,
      hint: Text(widget.hint ?? widget.items.first, style: TextStyle(fontSize: 14.0, color: widget.colorBorder ?? Colors.grey)),
      // icon: Icon(Icons.arrow_drop_down, color: widget.colorBorder ?? Colors.grey),
      // itemHeight: widget.customize! ? 40 : 30,
      items: widget.items
          .map((String items) => DropdownMenuItem(
              value: items,
              child: Row(
                children: [
                  if (widget.customize ?? false) Padding(padding: const EdgeInsets.only(right: 10.0), child: showIconByTitle(items)),
                  Text(items, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14, color: Colors.black)),
                ],
              )))
          .toList(),
      onChanged: (String? newValue) {
        setState(() {
          widget.data = newValue!;
          widget.onSelected!(widget.data!);
        });
      },
    );
  }
}
