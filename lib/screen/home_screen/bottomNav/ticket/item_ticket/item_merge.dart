import 'package:flutter/material.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../../../../../utils/accessories/size/size.dart';
import '../../../../../model/home/contacts/ticket_contact.dart';
import '../../../../../utils/date_common.dart';
import '../../../../../utils/funtion_common.dart';
import '../screen/screen_newTicket.dart';

enum MergeLink { link, merge }

class ItemMerge extends StatefulWidget {
  ItemMerge({
    Key? key,
    required this.data,
    required this.onTap,
    required this.selected,
    this.mergeHome = false,
  }) : super(key: key);
  Datas2 data;
  Function onTap;
  bool selected;
  bool mergeHome;

  @override
  State<ItemMerge> createState() => _ItemMergeState();
}

class _ItemMergeState extends State<ItemMerge> with AutomaticKeepAliveClientMixin {
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var item = widget.data;
    return GestureDetector(
        onTap: () {
          widget.onTap();
        },
        child: Stack(
          children: [
            ItemTicket(
                indexx: 1,
                ticket: item.title,
                contentSystem: item.getTicketsDetail.isEmpty ? "" : item.getTicketsDetail.first.contentSystem,
                channel: item.channel,
                status: item.status,
                fullnameContact: item.requesterInfo.fullname,
                type: item.type,
                priority: item.priority,
                isDeleted: item.isDeleted,
                title: item.title,
                id: item.id,
                stringCategory: item.categoryString,
                types: item.types,
                hasView: true,
                fullnameAssign: item.getTicketAssigncontact.fullname,
                ticketId: item.ticketId,
                content: item.getTicketsDetail.isEmpty ? "" : item.getTicketsDetail.first.content,
                datecreate: item.datecreate),
            Positioned(
                right: 10,
                top: -2,
                child: widget.selected == false
                    ? widget.mergeHome
                        ? Icon(Icons.check_circle, color: Colors.grey)
                        : Icon(Icons.add_circle, color: Colors.grey)
                    : const Icon(Icons.check_circle, color: Colors.green))
          ],
        )
        // Container(
        //   margin: const EdgeInsets.symmetric(vertical: 5.0),
        //   padding: const EdgeInsets.all(8.0),
        //   decoration: BoxDecoration(border: Border.all(width: 0.5), borderRadius: const BorderRadius.all(Radius.circular(8.0))),
        //   child: Row(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Padding(
        //         padding: const EdgeInsets.only(top: 4.0),
        //         child: CircleAvatar(
        //             minRadius: 14,
        //             backgroundColor: Colors.blue,
        //             child: Text(widget.data.requesterInfo.fullname[0].toUpperCase(), style: const TextStyle(color: kWhiteColor))),
        //       ),
        //       Expanded(
        //         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        //           Row(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //             children: [
        //               Container(
        //                   width: MediaQuery.of(context).size.width * 0.42,
        //                   padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
        //                   // color: kBackGroundItemMerge,
        //                   child: Text(
        //                     "[#${widget.data.ticketId}] ${widget.data.title}",
        //                     style: const TextStyle(fontSize: 14.0),
        //                     maxLines: 2,
        //                   )),
        //               Container(
        //                 padding: const EdgeInsets.only(top: 5),
        //                 child: Text(
        //                     style: const TextStyle(color: Colors.grey, fontSize: 11.0),
        //                     maxLines: 2,
        //                     textAlign: TextAlign.end,
        //                     (DateCommon.readTimestamp(widget.data.datecreate.toInt()))),
        //               ),
        //               // const SizedBox(width: 14.0),
        //               Align(
        //                 alignment: Alignment.centerRight,
        //                 child: Container(
        //                   padding: EdgeInsets.only(left: 10.0),
        //                   child: widget.selected == false
        //                       ? widget.mergeHome
        //                           ? Icon(Icons.check_circle, color: Colors.grey)
        //                           : Icon(Icons.add_circle, color: Colors.grey)
        //                       : const Icon(Icons.check_circle, color: Colors.green),
        //                 ),
        //               ),
        //             ],
        //           ),
        //           Container(
        //             width: 250,
        //             padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
        //             child: widget.data.getTicketsDetail.isEmpty
        //                 ? const SizedBox()
        //                 : Text(
        //                     widget.data.getTicketsDetail.last.content == ""
        //                         ? widget.data.getTicketsDetail.last.contentSystem
        //                         : widget.data.getTicketsDetail.last.content,
        //                     maxLines: 1,
        //                     style: TextStyle(color: Colors.grey, fontSize: textMini)),
        //           ),
        //           Row(
        //             mainAxisSize: MainAxisSize.min,
        //             children: [
        //               Container(
        //                   decoration: BoxDecoration(
        //                       color: buildColor(),
        //                       border: Border.all(width: 0.5, color: Colors.black26),
        //                       borderRadius: const BorderRadius.all(Radius.circular(8.0))),
        //                   padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
        //                   child: Text(
        //                       overflow: TextOverflow.ellipsis,
        //                       FunctionCommon.titleStatus(widget.data.status).toUpperCase(),
        //                       style: const TextStyle(color: Colors.white, fontSize: 10.0))),
        //               Padding(
        //                 padding: const EdgeInsets.only(right: 5.0, left: 5.0),
        //                 child: Container(
        //                     decoration: BoxDecoration(
        //                         border: Border.all(color: Colors.black26),
        //                         borderRadius: const BorderRadius.all(Radius.circular(8.0))),
        //                     padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 1.0),
        //                     child: colorPriotiry()),
        //               ),
        //               Container(
        //                   decoration: BoxDecoration(
        //                       borderRadius: const BorderRadius.all(Radius.circular(8.0)),
        //                       border: Border.all(color: Colors.black26, width: 1.0)),
        //                   padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
        //                   child: Text(
        //                       overflow: TextOverflow.ellipsis,
        //                       widget.data.channel,
        //                       style: const TextStyle(color: Colors.black26, fontSize: 10.0))),
        //             ],
        //           ),
        //
        //           // const Text("Từ: Thảo - 23/06/2022 11:30pm",
        //           //     style: TextStyle(fontSize: 12.0, fontStyle: FontStyle.italic))
        //         ]),
        //       ),
        //     ],
        //   ),
        // ),
        );
  }

  Widget item({required String value, required Color? color}) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(FunctionCommon.titlePriority(value), style: TextStyle(color: color, fontSize: 10.0)));
  }

  Widget colorPriotiry() {
    return Column(
      children: [
        // if (widget.priority == 0)
        //   item(value: 'asds', color: '#fff000'.ConvertHextoColor())
        // else
        if (widget.data.priority == 4)
          item(value: 'Low', color: kLowPriority)
        else if (widget.data.priority == 3)
          item(value: 'Normal', color: kNormalPriority)
        else if (widget.data.priority == 2)
          item(value: 'High', color: kHighPriority)
        else if (widget.data.priority == 1)
          item(value: 'Urgent', color: kUrgentPriority)
        else if (widget.data.priority == null)
          item(value: '-', color: kGreyText)
      ],
    );
  }

  Color buildColor() {
    Color color;
    var input = widget.data.status.toString();
    if (input == 'Open') {
      color = kOpenStatus;
    } else if (input == 'Closed') {
      color = kSolvedStatus;
    } else if (input == 'New') {
      color = kNewStatus;
    } else if (input == 'Pending') {
      color = kPendingStatus;
    } else {
      color = kSolvedStatus;
    }
    return color;
  }

  var sds = {
    "data": ["asdasa", "dasdas", "dasdas"],
    "template_id": "id"
  };

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}
