import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/constants.dart';
import 'package:path/path.dart';

Color colors = const Color.fromARGB(255, 167, 167, 167);

class ItemTicket extends StatefulWidget {
  ItemTicket(
      {Key? key,
      required this.id,
      required this.sdt,
      required this.dateTime,
      required this.description,
      required this.title,
      required this.urlDetail,
      required this.urlContent,
      required this.status,
      required this.name})
      : super(key: key);

  final String dateTime;
  final String id;
  final String? urlContent;
  final String? urlDetail;
  final String title;
  final String description;
  final String sdt;
  final String status;
  final String name;

  @override
  State<ItemTicket> createState() => _ItemTicketState();
}

class _ItemTicketState extends State<ItemTicket> {
  bool _isVisib = true;
  @override
  Widget build(BuildContext context) {
    // double c_width = MediaQuery.of(context).size.width * 0.5;

    return GestureDetector(
        onLongPress: () {
          setState(() {
            _isVisib = !_isVisib;
            print(_isVisib);
          });
        },
        child:
            _isVisib == true ? _buildBody(context) : _buildBodyDelete(context));
  }

  _buildBody(BuildContext context) {
    SizeExtension().init(context);
    double? text = SizeExtension.textSize(10.0);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(widget.name.substring(0, 1), style: const TextStyle(color: Colors.white),)),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(left: kDefaultPaddingScale + 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${widget.id}-${widget.name}',
                  maxLines: 1,
                  style: TextStyle(color: colors),
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Text(
                  widget.title,
                  maxLines: 3,
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Container(
                  // width: c_width,
                  child: Text(widget.description,
                      maxLines: 1, style: TextStyle(color: colors)),
                )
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
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                child: Container(
                  height: 20.0,
                  width: 50.0,
                  color: Colors.red,
                  child: Center(
                      child: Text(
                    widget.status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  )),
                ),
              )
            ],
          ),
        )
      ]),
    );
  }

  _buildBodyDelete(BuildContext context) {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.grey[100],
            child: const Icon(
              Icons.check,
              color: Colors.green,
            )),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${widget.id}-${widget.name}',
                  maxLines: 1,
                  style: TextStyle(color: colors),
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Text(
                  widget.title,
                  maxLines: 1,
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Container(
                  // width: c_width,
                  child: Text(widget.description,
                      maxLines: 1, style: TextStyle(color: colors)),
                )
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatTime(DateTime.now()),
                style: TextStyle(color: colors),
              ),
              Container(
                height: 20.0,
                width: 50.0,
                color: Colors.red,
                child: Center(
                    child: Text(
                  widget.status,
                  style: const TextStyle(color: Colors.white),
                )),
              )
            ],
          ),
        )
      ]),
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
