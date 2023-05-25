import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';

import '../../../../../utils/date_common.dart';

class ItemContact extends StatelessWidget {
  String email;
  String name;
  String phone;
  int date;
  ItemContact(
      {Key? key,
      required this.email,
      required this.name,
      required this.date,
      required this.phone})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.55),
      child: Container(
        child: Column(children: [
          Row(
            children: [
              Expanded(
                flex: 1,
                child: CircleAvatar(
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/userunknow.png',
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1,
                      ),
                      Text(
                        email,
                        style: TextStyle(color: Colors.grey, fontSize: 13.0),
                        maxLines: 1,
                      ),
                      Text(
                        phone,
                        style: TextStyle(color: Colors.grey, fontSize: 13.0),
                        maxLines: 1,
                      )
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text(DateCommon.formatTime(date),
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            ],
          )
        ]),
      ),
    );
  }
}
