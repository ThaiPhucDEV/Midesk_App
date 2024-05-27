import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

class SizeExtension {
  static MediaQueryData? mediaQueryData;
  static double? screenWidth = 350;
  static double? screenHeight = 580;
  static double? blockSizeHorizontal;
  static double? blockSizeVertical;
  static double? _safeAreaHorizontal;
  static double? _safeAreaVertical;
  static double? safeBlockHorizontal;
  static double? safeBlockVertical;
  static double? scale;
  static double maxWidth = mediaQueryData!.size.width;
  static double maxHeight = mediaQueryData!.size.height;
  

  static int? scaleSize;
  void init(BuildContext context) {
    mediaQueryData = MediaQuery.of(context);
    screenWidth = mediaQueryData?.size.width;
    screenHeight = mediaQueryData?.size.height;
    // width = height - height * 10;
    blockSizeHorizontal = screenWidth! / 100;
    blockSizeVertical = screenHeight! / 100;
    // height - height * 1;
    _safeAreaHorizontal =
        mediaQueryData!.padding.left + mediaQueryData!.padding.right;
    _safeAreaVertical =
        mediaQueryData!.padding.top + mediaQueryData!.padding.bottom + 10;

    safeBlockHorizontal = (screenWidth! - _safeAreaHorizontal!) / 100;
    safeBlockVertical = (screenHeight! - _safeAreaVertical!) / 100;
  }

  static double? textSize(double size) {
    const guidelineBaseWidth = 350.0;
    scale = (screenWidth! / guidelineBaseWidth) * size;
    // print('size scale');
    // print(scale);
    return scale;
  }

  static int? topTimeSize(int size) {
    const guidelineBaseWidth = 350.0;
    int scales = (screenWidth! / screenWidth! * size) as int;
    return scales;
  }

  static double? sizeBox(double size) {
    const guidelineBaseWidth = 350.0;
    scale = screenWidth! / screenWidth! * size;
    // print("scale + .$scale");
    return scale;
  }
}
