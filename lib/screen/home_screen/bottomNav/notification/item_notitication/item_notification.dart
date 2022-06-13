import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/constants.dart';

class ItemNotifications extends StatelessWidget {
  String name;
  String description;
  String title;
  VoidCallback voidCallback;
  ItemNotifications({
    Key? key,
    required this.name,
    required this.voidCallback,
    required this.description,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: voidCallback,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.60),
        child: Container(
            padding: const EdgeInsets.all(2.0),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: CircleAvatar(
                      backgroundColor: Colors.blue, child: Text(name)),
                ),
                Expanded(
                  flex: 5,
                  child: Container(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                        ),
                        const SizedBox(
                          height: 5.0,
                        ),
                        Text(
                          description,
                          style: const TextStyle(color: Colors.grey),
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
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              ],
            )),
      ),
    );
  }

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('d/M/y').format(time);
      return dateString;
    }
    return 'n/a';
  }
}
