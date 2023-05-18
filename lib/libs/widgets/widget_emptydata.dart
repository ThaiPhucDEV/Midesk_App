import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_svg/svg.dart';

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
        SvgPicture.asset('assets/icon/nulldata.svg', color: kGreyText),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            title ?? 'Empty Data !',
            style: TextStyleCustom.dynamicLightTextStyle(textColor: kGreyText),
          ),
        )
      ],
    ));
  }
}
