import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_details_ticket.dart';

class ItemTicket extends StatelessWidget { 
  ItemTicket(
      {Key? key, 
      required this.id,
      required this.sdt,
      required this.dateTime,
      required this.description,
      required this.title,
      required this.status})
      : super(key: key);

  final String dateTime;
  final String id;
  final String title;
  final String description;
  final String sdt;
  final String status;
  @override
  Widget build(BuildContext context) {
    Color colors = const Color.fromARGB(255, 167, 167, 167);

    return InkWell(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const DetailTicketScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(8.0),
        child: Row(children: [
          const CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text('A'),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#$id-$sdt',
                    maxLines: 1,
                    style: TextStyle(color: colors),
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    title,
                    maxLines: 1,
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(description,
                      maxLines: 1, style: TextStyle(color: colors))
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatTime(DateTime.now())}',
                  style: TextStyle(color: colors),
                ),
                Container(
                  height: 20.0,
                  width: 50.0,
                  color: Colors.red,
                  child: Center(
                      child: Text(
                    status,
                    style: const TextStyle(color: Colors.white),
                  )),
                )
              ],
            ),
          )
        ]),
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
