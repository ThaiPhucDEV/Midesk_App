import 'package:flutter/material.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import '../../accessories/style/HexColor.dart';
import '../../components/text_customize.dart';

class EmptyData extends StatelessWidget {
  EmptyData({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/images/nulldata.png', color: kGreyText.withOpacity(0.3), width: 80.0, height: 80.0),
      const SizedBox(height: 6.0),
      Text(translation(context).emptyData,
          style: TextStyleCustom.dynamicLightTextStyle(textColor: kGreyText.withOpacity(0.5), fontSize: 14.0))
    ]));
  }
}
