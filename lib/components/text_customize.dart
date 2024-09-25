import 'package:flutter/material.dart';

import '../utils/accessories/style/HexColor.dart';

class TextStyleCustom {
  // static const double _space004 = 0.04;

  static TextStyle dynamicTextStyleUnderline(
          {double fontSize = 13, Color textColor = kBlackColor, double? lineHeight, FontWeight fontWeight = FontWeight.normal}) =>
      TextStyle(
          fontSize: fontSize,
          color: textColor,
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontFamily: 'Inter-Regular',
          fontWeight: fontWeight,
          decoration: TextDecoration.underline);

  static TextStyle dynamicRegularTextStyle(
          {double fontSize = 12, Color textColor = kTextColor, double? lineHeight, FontWeight fontWeight = FontWeight.normal}) =>
      TextStyle(
          fontSize: fontSize,
          color: textColor,
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontFamily: 'Inter-Regular',
          fontWeight: fontWeight);

  static TextStyle dynamicBoldTextStyle(
          {double fontSize = 12, Color textColor = kTextColor, double? lineHeight, FontWeight fontWeight = FontWeight.bold}) =>
      TextStyle(
          fontSize: fontSize,
          color: textColor,
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontFamily: 'Inter-Bold',
          fontWeight: fontWeight);

  static TextStyle dynamicSemiBoldTextStyle(
          {double fontSize = 12, Color textColor = kTextColor, double? lineHeight, FontWeight fontWeight = FontWeight.normal}) =>
      TextStyle(
          fontSize: fontSize,
          color: textColor,
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontFamily: 'Inter-SemiBold',
          fontWeight: fontWeight);

  static TextStyle dynamicLightTextStyle({
    double fontSize = 12,
    Color textColor = kTextColor,
    double? lineHeight,
    FontStyle? fontStyle = FontStyle.normal,
    FontWeight fontWeight = FontWeight.normal,
  }) =>
      TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontStyle: fontStyle,
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontFamily: 'Inter-Light',
          fontWeight: fontWeight);

  static TextStyle dynamicMediumTextStyle({
    double fontSize = 12,
    Color textColor = kTextColor,
    double? lineHeight,
    FontStyle fontstyle = FontStyle.normal,
    FontWeight fontWeight = FontWeight.normal,
  }) =>
      TextStyle(
          fontSize: fontSize,
          fontStyle: fontstyle,
          color: textColor,
          fontFamily: 'Inter-Medium',
          height: lineHeight == null ? lineHeight : lineHeight / fontSize,
          fontWeight: fontWeight);
  //text title theme
  static titleLarge(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: fontWeight);
  static titleSmall(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.titleSmall!.copyWith(fontWeight: fontWeight);
  static titleMedium(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.titleMedium!.copyWith(color: kTextColor, fontWeight: fontWeight);

//text body theme
  static bodyLarge(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: fontWeight);
  static bodySmall(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(fontWeight: fontWeight);
  static bodyMedium(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(color: kTextColor, fontWeight: fontWeight);

//text body theme
  static labelLarge(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.labelLarge!.copyWith(fontWeight: fontWeight);
  static labelSmall(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.labelSmall!.copyWith(fontWeight: fontWeight);
  static labelMedium(BuildContext context, {Color textColor = kTextColor, FontWeight fontWeight = FontWeight.normal}) =>
      Theme.of(context).textTheme.labelMedium!.copyWith(color: kTextColor, fontWeight: fontWeight);
}
