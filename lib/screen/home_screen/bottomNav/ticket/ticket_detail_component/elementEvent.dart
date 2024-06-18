import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';

import '../../../../../model/home/ticket/ticket/item_event.dart';

class ElementEvent extends StatelessWidget {
  const ElementEvent({super.key, required this.item, required this.onDelete, required this.onUpdate});

  final EventTicket item;
  final Function onUpdate;
  final Function onDelete;
  String getTimeDifference(DateTime targetDate) {
    DateTime currentDate = DateTime.now();
    // Kiểm tra nếu thời điểm đích lớn hơn thời điểm hiện tại
    if (targetDate.isAfter(currentDate)) {
      // Nếu đúng, hoán đổi vị trí giữa targetDate và currentDate
      DateTime temp = currentDate;
      currentDate = targetDate;
      targetDate = temp;
    }
    Duration difference = currentDate.difference(targetDate);
    if (difference.inDays >= 365) {
      int yearsDifference = difference.inDays ~/ 365;
      return '$yearsDifference năm';
    }
    if (difference.inDays >= 30) {
      int monthsDifference = difference.inDays ~/ 30;
      return '$monthsDifference tháng';
    } else if (difference.inDays >= 7) {
      int weeksDifference = difference.inDays ~/ 7;
      return '$weeksDifference tuần';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ngày';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} giờ';
    } else {
      return '${difference.inMinutes} phút';
    }
  }

  bool checkExpired() {
    DateTime target = DateTime.parse(item.remindTime);
    DateTime currentDate = DateTime.now();
    return target.isAfter(currentDate);
  }

  @override
  Widget build(BuildContext context) {
    var formatEvent = DateFormat('dd-MM-yyyy HH:mm');
    print('time ${DateTime.parse(item.remindTime)}');
    return Row(
      children: [
        Expanded(
          child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.2)),
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.fromLTRB(10.0, 12.0, 0, 12.0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.calendar_month, color: Colors.black, size: 18),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                      width: SizeExtension.maxWidth * 0.7,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                              child: Text(
                            item.eventTitle,
                            maxLines: 2,
                            style: TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          )),
                          Text("\t(${item.eventName})", maxLines: 1, style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      )),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 2.0, 2.0, 2.0),
                    child: Row(children: [
                      const Icon(color: Colors.black, Icons.timer_outlined, size: 16),
                      const SizedBox(width: 3),
                      Text(formatEvent.format(DateTime.parse(item.remindTime)),
                          style: TextStyle(color: item.eventStatus == 'publish' ? Colors.green : Colors.redAccent)),
                      SizedBox(
                          width: 130,
                          child: Text(
                              "\t(${getTimeDifference(DateTime.parse(item.remindTime))} ${checkExpired() ? "" : "trước"}) ",
                              maxLines: 1))
                    ]),
                  ),
                  Row(children: [
                    Text("Thời điểm: ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                    SizedBox(
                        width: SizeExtension.maxWidth * 0.5,
                        child: Text(
                          item.eventLocation,
                          maxLines: 1,
                        ))
                  ]),
                  Row(children: [
                    const Text("Ghi chú: ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                    SizedBox(
                        width: SizeExtension.maxWidth * 0.5,
                        child: Text(
                          item.note,
                          maxLines: 1,
                        ))
                  ])
                ])
              ])),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 5),
          child: Column(
            children: [
              if (item.eventStatus == 'publish')
                SizedBox.square(
                  dimension: 25,
                  child: InkResponse(
                    radius: 18,
                    onTap: () {
                      onUpdate();
                    },
                    child: const Icon(Icons.edit, color: Colors.grey, size: 18.0),
                  ),
                ),
              const SizedBox(height: 10.0),
              if (item.eventStatus == 'publish')
                SizedBox.square(
                  dimension: 25,
                  child: InkResponse(
                    radius: 18,
                    onTap: () => onDelete(),
                    child: const Icon(Icons.highlight_remove_sharp, color: Colors.red, size: 18.0),
                  ),
                )
            ],
          ),
        ),
      ],
    );
  }
}
