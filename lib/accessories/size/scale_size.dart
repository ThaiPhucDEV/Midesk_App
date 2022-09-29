import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

class SizeExtension {
  static MediaQueryData? _mediaQueryData;
  static double? screenWidth = 350;
  static double? screenHeight = 580;
  static double? blockSizeHorizontal;
  static double? blockSizeVertical;
  static double? _safeAreaHorizontal;
  static double? _safeAreaVertical;
  static double? safeBlockHorizontal;
  static double? safeBlockVertical;
  static double? scale;

  static int? scaleSize;
  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData?.size.width;
    screenHeight = _mediaQueryData?.size.height;
    // width = height - height * 10;
    blockSizeHorizontal = screenWidth! / 100;
    blockSizeVertical = screenHeight! / 100;
    // height - height * 1;
    _safeAreaHorizontal =
        _mediaQueryData!.padding.left + _mediaQueryData!.padding.right;
    _safeAreaVertical =
        _mediaQueryData!.padding.top + _mediaQueryData!.padding.bottom + 10;

    safeBlockHorizontal = (screenWidth! - _safeAreaHorizontal!) / 100;
    safeBlockVertical = (screenHeight! - _safeAreaVertical!) / 100;
  }

  static double? textSize(double size) {
    const guidelineBaseWidth = 350.0;
    scale = (screenWidth! / guidelineBaseWidth) * size;
    print('size scale');
    print(scale);
    return scale;
  }
}
