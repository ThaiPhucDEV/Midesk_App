// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:html/parser.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';

import '../../../../../utils/date_common.dart';
import '../../../../../utils/datemonth_language.dart';

class ItemNotifications extends StatelessWidget {
  String name;
  String description;
  String title;
  int date;
  String ticket_title;
  bool hasView;
  VoidCallback? voidCallback;
  ItemNotifications({
    Key? key,
    required this.date,
    required this.ticket_title,
    required this.hasView,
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

    return Column(
      children: [
        InkWell(
            onTap: voidCallback,
            child: Container(
                // margin: const EdgeInsets.symmetric(vertical: 0, horizontal: 15.0),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                  color: hasView == false ? Colors.grey[200] : kWhiteColor,
                ),
                // elevation: 1.0 / 2,
                child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding / 2 + 5,
                        vertical: kDefaultPadding / 2),
                    child: Column(children: [
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(right: 12.0, top: 5.0),
                              child: Image.asset(
                                'assets/images/bell_ring.png',
                                height: 25.0,
                              ),
                            ),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(_parseHtmlString(title),
                                      maxLines: 2,
                                      style: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: hasView == false
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                          color: Colors.black)),
                                  Padding(
                                      padding: const EdgeInsets.only(top: 5.0),
                                      child: Text(
                                          description == "Unknown"
                                              ? translation(context).unknow
                                              : _parseHtmlString(description),
                                          maxLines: 2,
                                          style: const TextStyle(
                                              fontStyle: FontStyle.italic,
                                              fontSize: 12.0,
                                              color: Colors.grey))),
                                  Align(
                                      alignment: Alignment.bottomLeft,
                                      // ignore: avoid_unnecessary_containers
                                      child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 5.0),
                                          // ignore: unnecessary_string_interpolations
                                          child: Text(
                                              '${TranslateMinHours.numberMinHours} ${DateMonthLanguage.getTitle(TranslateMinHours.displayMinHours(date))}',
                                              textAlign: TextAlign.left,
                                              style: const TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 133, 132, 132),
                                                  fontSize: 11.0,
                                                  fontStyle:
                                                      FontStyle.normal))))
                                ]))
                          ])
                    ])))),
        Divider(thickness: 1, indent: 55.0)
      ],
    );
  }
}
