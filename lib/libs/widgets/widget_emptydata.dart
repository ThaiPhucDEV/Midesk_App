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
        Image.asset(
          'assets/images/nulldata.png',
          color: kGreyText,
          width: 80.0,
          height: 80.0,
        ),
        const SizedBox(height: 6.0),
        Text(
          title ?? 'Empty data!',
          style: TextStyleCustom.dynamicLightTextStyle(
              textColor: kGreyText, fontSize: 14.0),
        )
      ],
    ));
  }
}
