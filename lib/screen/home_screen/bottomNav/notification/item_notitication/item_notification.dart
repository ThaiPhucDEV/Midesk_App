import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:html/parser.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/constants.dart';

import '../../../../../utils/date_common.dart';

class ItemNotifications extends StatelessWidget {
  String name;
  String description;
  String title;
  int date;
  VoidCallback? voidCallback;
  ItemNotifications({
    Key? key,
    required this.date,
    required this.name,
    this.voidCallback,
    required this.description,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String _parseHtmlString(String htmlString) {
      var document = parse(htmlString);

      String parsedString =
          parse(document.body?.text ?? "null").documentElement?.text ?? "null2";

      return parsedString;
    }

    return InkWell(
      onTap: voidCallback,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding / 2 + 5, vertical: kDefaultPadding / 4),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: SvgPicture.asset(
                'assets/icon/bellring.svg',
                width: 35.0,
                height: 35.0,
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _parseHtmlString(title),
                    maxLines: 2,
                    style: const TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: Text(
                      _parseHtmlString(description),
                      maxLines: 2,
                      style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 12.0,
                          color: Colors.grey),
                    ),
                  )
                ],
              ),
            ),
            Flexible(
              child: Text('${DateCommon.readTimestampToDate(date)}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11.0,
                      fontStyle: FontStyle.italic)),
            )
          ],
        ),
      ),
    );
  }
}
