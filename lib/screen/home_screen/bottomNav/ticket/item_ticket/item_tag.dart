import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';

class ItemTag extends StatefulWidget {
  ItemTag({Key? key, required this.itemtag}) : super(key: key);
  dynamic itemtag;
  @override
  State<ItemTag> createState() => _ItemTagState();
}

class _ItemTagState extends State<ItemTag> {
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (widget.itemtag == [] || widget.itemtag == null) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
            style: TextStyle(color: Colors.black),
          ),
        )
      ] else if (widget.itemtag == 'Midesk') ...[
        item(value: 'Midesk', color: '#B5E9BE'.ConvertHextoColor())
      ] else if (widget.itemtag == 'MiCXM') ...[
        item(value: 'MiCXM', color: '#B85BEA'.ConvertHextoColor())
      ] else if (widget.itemtag == 'MiPBX ') ...[
        item(value: 'MiPBX', color: '#239574'.ConvertHextoColor())
      ] else if (widget.itemtag == 'misscall') ...[
        item(value: 'misscall', color: '#FF0000'.ConvertHextoColor())
      ] else ...[
        item(value: widget.itemtag, color: Colors.blue)
      ]
    ]);
  }

  Widget item({required String value, required Color color}) {
    return Padding(
      padding: const EdgeInsets.only(right: 5.0),
      child: Container(
        child: Text(
          value.toString(),
          style: TextStyle(color: Colors.white, fontSize: textSmall),
        ),
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
      ),
    );
  }
}
