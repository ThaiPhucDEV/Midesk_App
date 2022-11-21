import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';

class functionCommon {
  //text
  static String textCategory(String kq1, String kq2, String kq3) {
    var rs = '';
    if (kq1 == '-') {
      return rs = '-';
    }
    if (kq1 != '-' && kq2 != '-' && kq3 == '-') {
      rs = kq1 + '/$kq2';
    } else {
      rs = kq1 + '/$kq2' + '/$kq3';
    }
    return rs;
  }

  textSub(String data) {
    return Text(
      data,
      style: TextStyle(color: ColorHex.kSubtitle.ConvertHextoColor()),
    );
  }

//icon file
  dynamic iconFile(var files) {
    var type;
    if (files == 'pdf') {
      type = SvgPicture.asset(
        'assets/icon/pdf-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'docx') {
      type = SvgPicture.asset(
        'assets/icon/docx-icon.svg',
        height: 25.0,
        width: 25.0,
      );
    } else if (files == 'png' || files == 'jpg') {
      type = SvgPicture.asset(
        'assets/icon/image-com.svg',
        height: 25.0,
        width: 25.0,
      );
    }
    return type ??
        SvgPicture.asset(
          'assets/icon/nulldata.svg',
          height: 30.0,
          width: 30.0,
        );
  }
  //File , get image from stogae,pdf,...

}
