import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

import '../../accessories/style/HexColor.dart';
import '../../components/text_customize.dart';

class EmptyDataWidget extends StatelessWidget {
  EmptyDataWidget({super.key, this.title});
  String? title;
  @override
  Widget build(BuildContext context) {
    return Center(
        child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/nulldata.png',
          color: kGreyText,
          height: 80.0,
          width: 80.0,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            title ?? translation(context).emptyData,
            style: TextStyleCustom.dynamicLightTextStyle(textColor: kGreyText),
          ),
        )
      ],
    ));
  }
}
