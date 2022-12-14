import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/utils/app_string.dart';

class ItemTag extends StatelessWidget {
  ItemTag({Key? key, required this.itemtag}) : super(key: key);
  String itemtag;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      if (itemtag == [] || itemtag == null || itemtag == "") ...[
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
          child: Text(
            '-',
            style: TextStyle(color: Colors.black),
          ),
        )
      ] else if (itemtag == AppString.textMidesk) ...[
        item(value: AppString.textMidesk, color: kMideskTag)
      ] else if (itemtag == AppString.textMiCXM) ...[
        item(value: AppString.textMiCXM, color: kMiCXMTag)
      ] else if (itemtag == AppString.textMiPCX) ...[
        item(value: AppString.textMiPCX, color: kMiPBXTag)
      ] else if (itemtag == AppString.textMisscall) ...[
        item(value: AppString.textMisscall, color: kMisscallTag)
      ] else ...[
        item(value: itemtag, color: Colors.blue)
      ]
    ]);
  }

  Widget item({required String value, required Color color}) {
    return InputChip(
      labelPadding: EdgeInsets.zero,
      onDeleted: () {},
      label: Text(
        value.toString(),
        style: TextStyle(color: Colors.white, fontSize: textSmall),
      ),
      backgroundColor: color,
    );
  }
}
