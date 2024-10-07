import 'package:flutter/material.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import '../../../utils/accessories/style/HexColor.dart';
import '../../../utils/components/text_customize.dart';

class EmptyData extends StatelessWidget {
  EmptyData({super.key, this.height = 80, this.width = 80, this.changeTitle = ''});
  double height, width;
  String changeTitle;
  @override
  Widget build(BuildContext context) {
    String data = '';
    if (changeTitle != '') {
      data = changeTitle;
    } else {
      data = translation(context).emptyData;
    }
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/images/emptydata.png', color: kGreyText.withOpacity(0.3), width: height, height: width),
      const SizedBox(height: 6.0),
      Text(data, style: TextStyleCustom.dynamicLightTextStyle(textColor: kGreyText.withOpacity(0.5), fontSize: 14.0))
    ]));
  }
}
