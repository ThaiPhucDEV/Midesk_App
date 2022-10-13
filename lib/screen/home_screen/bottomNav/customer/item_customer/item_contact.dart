import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/constants.dart';

class ItemContact extends StatelessWidget {
  String nameCircel;
  String email;
  String name;
  String date;
  ItemContact(
      {Key? key,
      required this.nameCircel,
      required this.email,
      required this.name,
      required this.date})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final _random = Random();
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
      child: Container(
        child: Column(children: [
          Row(
            children: [
              Expanded(
                flex: 1,
                child: CircleAvatar(
                    backgroundColor: Colors
                            .primaries[_random.nextInt(Colors.primaries.length)]
                        [_random.nextInt(9) * 100],
                    child: Image.asset('assets/images/user_4.png')),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: '#69BC86'.ConvertHextoColor()),
                        maxLines: 1,
                      ),
                      const SizedBox(
                        height: 5.0,
                      ),
                      Text(
                        email,
                        style: TextStyle(color: Colors.grey),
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
                    Text('${formatTime(DateTime.now())}',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            ],
          )
        ]),
      ),
    );
  }

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy').format(time);
      return dateString;
    }
    return 'n/a';
  }
}
