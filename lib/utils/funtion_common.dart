import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';

class functionCommon {
  //text
  static String textCategory(List<String> list, TicketDetailState state) {
    print(list);
    if (list.isEmpty) {
      return ''; // kh pai
    }
    return list.reduce((value, element) => '$value/$element');
  }

  textSub(String data) {
    return Text(
      data,
      style: TextStyle(color: kBlackColor),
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
    } else if (files == 'xlsx') {
      type = SvgPicture.asset(
        'assets/icon/excel.svg',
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
