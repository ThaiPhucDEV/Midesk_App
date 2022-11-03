import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/utils/date_common.dart';

import '../../../../../accessories/size/scale_size.dart';
import '../screen/screen_details_ticket.dart';

Color colors = const Color.fromARGB(255, 167, 167, 167);

class ItemTicket extends StatefulWidget {
  ItemTicket({
    Key? key,
    required this.indexx,
    this.ticket,
    required this.contentSystem,
    required this.channel,
    required this.status,
    required this.fullnameContact,
    required this.type,
    required this.priority,
    required this.title,
    required this.id,
    required this.fullnameAssign,
    required this.ticketId,
    required this.content,
    required this.datecreate,
  }) : super(key: key);
  final Tickets? ticket;
  final String fullnameContact, title, content, contentSystem, type;
  final String status, channel, fullnameAssign;
  final int datecreate, priority, id;
  var ticketId;
  int indexx;
  @override
  State<ItemTicket> createState() => _ItemTicketState();
}

class _ItemTicketState extends State<ItemTicket>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  ValueNotifier<bool> isVisible = ValueNotifier(false);
  bool isvalueColor = false;
  int isCount = 0;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
        valueListenable: isVisible,
        builder: (_, value, child) => InkWell(
            onLongPress: () {
              isVisible.value = !value;
              // kiểm tra value == false vì sau khi onPress value trong hàm này chưa đổi
              if (value == false) {
                context.read<TicketBloc>().selected.add(widget.ticket);
                BlocProvider.of<TicketBloc>(context).add(onLoadingTicket());
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
              }
              context.read<TicketBloc>().add(onLoadingTicket());
            },
            onTap: () {
              if (context.read<TicketBloc>().selected.isEmpty) {
                Navigator.push(_, MaterialPageRoute(builder: (context) {
                  return RepositoryProvider(
                    create: (context) => context.read<TicketRepository>(),
                    child: DetailTicketScreen(
                      id: widget.id.toString(),
                      indexx: widget.indexx,
                    ),
                  );
                })).whenComplete(() {
                  setState(() {
                    isCount = isCount + 1;
                  });
                });
              }

              // nếu selected không chứa ticket và selected không rỗng
              if (!context
                      .read<TicketBloc>()
                      .selected
                      .contains(widget.ticket) &&
                  context.read<TicketBloc>().selected.isNotEmpty) {
                // context.read<TicketBloc>().selected.add(widget.ticket);
                isVisible.value = true;
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
                context.read<TicketBloc>().add(onLoadingTicket());
                isVisible.value = false;
              }

              print('danh sách đang đc chọn');
              print(context.read<TicketBloc>().selected);
            },
            child: Column(
              children: [
                Container(), _buildBody(context)
                // value == false ? _buildBody(context) : _buildBodyDelete(context)
              ],
            )));
  }

  splitString(String text) {
    final splitted = text.split(' ');
    var kq = splitted.last;
    if (kq.contains("(")) {
      return kq = "U";
    }
    var c = kq.substring(0, 1);
    return c;
  }

  _buildBody(BuildContext context) {
    SizeExtension().init(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0.0),

      child: Column(
        children: [
          Container(
            // padding: const EdgeInsets.fromLTRB(6.0, 7.0, 10.0, 12.0),
            padding: const EdgeInsets.only(right: 10.0),
            child: Column(
              // mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: CircleAvatar(
                          radius: 18.0,
                          backgroundColor: Colors.blue,
                          child: Text(
                            splitString('${widget.fullnameContact}'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          )),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: Container(
                      //   width: MediaQuery.of(context).size.width * 0.75,
                      padding: const EdgeInsets.only(
                          top: 8.0, left: 8.0, bottom: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                      child: isCount == 0
                                          ? Text(
                                              [widget.ticketId].toString() +
                                                  " " +
                                                  widget.title.toString(),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: textMedium,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                          : Text(
                                              [widget.ticketId].toString() +
                                                  widget.title.toString(),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: textMedium,
                                              ),
                                            )),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 3.0),
                                    child: Text(
                                      '${DateCommon.readTimestamp(widget.datecreate.toInt())}',
                                      style: TextStyle(
                                          color: colors, fontSize: textTime),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3.0),
                                  width: SizeExtension.screenWidth! / 1.5,
                                  child: isCount == 0
                                      ? RichText(
                                          text: TextSpan(
                                            style: DefaultTextStyle.of(context)
                                                .style,
                                            children: <TextSpan>[
                                              const TextSpan(
                                                  text: 'by ',
                                                  style: TextStyle(
                                                      // fontWeight:
                                                      //     FontWeight.bold,
                                                      fontSize: 12.0)),
                                              TextSpan(
                                                  text:
                                                      '${widget.fullnameContact}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12.0)),
                                              const TextSpan(
                                                  text: ' assign to ',
                                                  style: TextStyle(
                                                      fontSize: 11.0)),
                                              TextSpan(
                                                  text:
                                                      ' ${widget.fullnameAssign}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12.0)),
                                            ],
                                          ),
                                        )
                                      : RichText(
                                          text: TextSpan(
                                            style: DefaultTextStyle.of(context)
                                                .style,
                                            children: <TextSpan>[
                                              const TextSpan(
                                                  text: 'by ',
                                                  style: TextStyle(
                                                      // fontWeight:
                                                      //     FontWeight.bold,
                                                      fontSize: 12.0)),
                                              TextSpan(
                                                  text:
                                                      '${widget.fullnameContact}',
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12.0)),
                                              const TextSpan(
                                                  text: ' assign to ',
                                                  style: TextStyle(
                                                      fontSize: 11.0)),
                                              TextSpan(
                                                  text:
                                                      '${widget.fullnameContact}',
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12.0)),
                                            ],
                                          ),
                                        )),
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                        flex: 6,
                                        child: (widget.content == null ||
                                                widget.content == "")
                                            ? Text('${widget.contentSystem}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: colors,
                                                    fontSize: textMini))
                                            : Text('${widget.content}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: colors,
                                                    fontSize: textMini))),
                                    const Expanded(child: Text(''))
                                  ],
                                ),
                              )
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5.0),
                                    child: Container(
                                        decoration: BoxDecoration(
                                            color: buildColor(),
                                            border: Border.all(
                                                width: 0.5,
                                                color: Colors.black26),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(8.0))),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 3.0, horizontal: 6.0),
                                        child: Text(
                                            overflow: TextOverflow.ellipsis,
                                            "${widget.status.toUpperCase()}",
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10.0))),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5.0),
                                    child: Container(
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.black26),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(8.0))),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 0.0, horizontal: 1.0),
                                        child: colorPriotiry()),
                                  ),
                                  Container(
                                      decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(8.0)),
                                          border: Border.all(
                                              color: Colors.black26,
                                              width: 1.0)),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 3.0, horizontal: 6.0),
                                      child: Text(
                                          overflow: TextOverflow.ellipsis,
                                          "${widget.channel}",
                                          style: const TextStyle(
                                              color: Colors.black26,
                                              fontSize: 10.0))),
                                ]),
                                widget.type == ""
                                    ? const SizedBox()
                                    : _buildItem(widget.type.toString()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
      // ),
    );
  }

  _buildItemChaCon(String type) {
    if (type == "parent") {
      return "CHA";
    } else if (type == "child") {
      return "CON";
    }
  }

  // _buildBodyDelete(BuildContext context) {
  //   // SizeExtension().init(context);
  //   // double? text = SizeExtension.textSize(10.0);

  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 5.0),
  //     child: ClipPath(
  //       clipper: const ShapeBorderClipper(
  //           shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.only(
  //                   topLeft: Radius.circular(10.0),
  //                   bottomLeft: Radius.circular(10.0)))),
  //       child: Container(
  //         decoration: BoxDecoration(
  //             border:
  //                 Border(left: BorderSide(color: buildColor(), width: 8.0))),
  //         child: Column(
  //           children: [
  //             Container(
  //               decoration: BoxDecoration(
  //                   border: Border.all(width: 0.2),
  //                   borderRadius: const BorderRadius.only(
  //                       topRight: Radius.circular(15.0),
  //                       bottomRight: Radius.circular(15.0)),
  //                   color:
  //                       // ?
  //                       '#211211211'.ConvertHextoColor()
  //                   // : '#FBFBFB'.ConvertHextoColor()
  //                   ),
  //               padding: const EdgeInsets.fromLTRB(10.0, 7.0, 10.0, 12.0),
  //               child: Row(children: [
  //                 Expanded(
  //                   flex: 4,
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Row(children: [
  //                         Expanded(
  //                           flex: 1,
  //                           child: CircleAvatar(
  //                               backgroundColor: Colors.grey[100],
  //                               child: const Icon(
  //                                 Icons.check,
  //                                 color: Colors.green,
  //                               )),
  //                         ),
  //                         Expanded(
  //                           flex: 8,
  //                           child: Container(
  //                             //   width: MediaQuery.of(context).size.width * 0.75,
  //                             padding: const EdgeInsets.only(
  //                                 top: 8.0, left: 10.0, bottom: 8.0),
  //                             child: Column(
  //                               crossAxisAlignment: CrossAxisAlignment.start,
  //                               children: [
  //                                 Padding(
  //                                   padding: const EdgeInsets.only(bottom: 5.0),
  //                                   child: Row(
  //                                     mainAxisAlignment:
  //                                         MainAxisAlignment.spaceBetween,
  //                                     children: [
  //                                       Expanded(
  //                                         flex: 3,
  //                                         child: Text(
  //                                           '${widget.ticket.getTicketContact.fullname ?? 'Unknow'} ', // '#${widget.ticket.requester} ',
  //                                           maxLines: 1,
  //                                           overflow: TextOverflow.ellipsis,
  //                                           style: TextStyle(
  //                                               color: '#69BC86'
  //                                                   .ConvertHextoColor(),
  //                                               fontWeight: FontWeight.w500,
  //                                               fontSize: textLarge),
  //                                         ),
  //                                       ),
  //                                       Flexible(
  //                                         child: Container(
  //                                             decoration: const BoxDecoration(
  //                                                 color: Colors.red),
  //                                             padding:
  //                                                 const EdgeInsets.symmetric(
  //                                                     vertical: 3.0,
  //                                                     horizontal: 8.0),
  //                                             child: Text(
  //                                                 overflow:
  //                                                     TextOverflow.ellipsis,
  //                                                 "${widget.ticket.channel}",
  //                                                 style: const TextStyle(
  //                                                     color: Colors.white))),
  //                                       )
  //                                     ],
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ),
  //                       ]),
  //                       Container(
  //                         padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
  //                         child: Row(
  //                           mainAxisSize: MainAxisSize.min,
  //                           children: [
  //                             Text(
  //                               '[${widget.ticket.ticketId}]',
  //                               maxLines: 1,
  //                               style: TextStyle(
  //                                   color: '#9E9E9E'.ConvertHextoColor(),
  //                                   fontSize: textSmall),
  //                             ),
  //                             Text(' '),
  //                             Expanded(
  //                               child: Text(
  //                                 '${widget.ticket.title}',
  //                                 maxLines: 2,
  //                                 overflow: TextOverflow.ellipsis,
  //                                 style: TextStyle(
  //                                   fontSize: SizeExtension.textSize(12.0),
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       Padding(
  //                         padding: const EdgeInsets.only(top: 5.0, bottom: 5.0),
  //                         // width: c_width,
  //                         child: (widget.ticket.getTicketsComment.content ==
  //                                     null ||
  //                                 widget.ticket.getTicketsComment.content == "")
  //                             ? Text(
  //                                 '${widget.ticket.getTicketsComment.contentSystem}',
  //                                 maxLines: 1,
  //                                 overflow: TextOverflow.ellipsis,
  //                                 style: TextStyle(
  //                                     color: colors, fontSize: textSmall))
  //                             : Text(
  //                                 '${widget.ticket.getTicketsComment.content}',
  //                                 maxLines: 1,
  //                                 overflow: TextOverflow.ellipsis,
  //                                 style: TextStyle(
  //                                     color: colors, fontSize: textSmall)),
  //                       )
  //                     ],
  //                   ),
  //                 ),
  //               ]),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  _buildItemLink() {
    return Padding(
      padding: const EdgeInsets.only(left: 5.0),
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0.5),
            color: '#D0D0D0'.ConvertHextoColor(),
            borderRadius: const BorderRadius.all(Radius.circular(4.0))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 1.0),
          child: Row(children: [
            SvgPicture.asset(
              'assets/icon/share-icon.svg',
              height: 10.0,
              width: 10.0,
            ),
            const Padding(
              padding: EdgeInsets.only(left: 2.0),
              child: Text(
                'CHA',
                style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold),
              ),
            )
          ]),
        ),
      ),
    );
  }

  _buildItem(String type) {
    return Container(
      width: 45.0,
      padding: const EdgeInsets.only(left: 5.0),
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0.5),
            color: '#D0D0D0'.ConvertHextoColor(),
            borderRadius: const BorderRadius.all(Radius.circular(4.0))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 1.0),
          child: Row(children: [
            SvgPicture.asset(
              'assets/icon/share-icon.svg',
              height: 10.0,
              width: 10.0,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 2.0),
              child: Text(
                _buildItemChaCon(type),
                style: const TextStyle(
                    fontSize: 10.0, fontWeight: FontWeight.bold),
              ),
            )
          ]),
        ),
      ),
    );
  }

  Widget item({required String value, required Color? color}) {
    return Container(
      child: Text(
        value.toString(),
        style: TextStyle(color: color, fontSize: 10.0),
      ),
      // color: color,
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
    );
  }

  Widget colorPriotiry() {
    return Column(
      children: [
        // if (widget.priority == 0)
        //   item(value: '', color: '#ffffff'.ConvertHextoColor())
        // else
        if (widget.priority == 4)
          item(value: 'Low', color: '#9715E7'.ConvertHextoColor())
        else if (widget.priority == 3)
          item(value: 'Normal', color: '#65CC14'.ConvertHextoColor())
        else if (widget.priority == 2)
          item(value: 'High', color: '#C8342A'.ConvertHextoColor())
        else if (widget.priority == 1)
          item(value: 'Urgent', color: '#F83636'.ConvertHextoColor())
      ],
    );
  }

  Color buildColor() {
    Color color;
    var value = widget.status.toString();
    if (value == 'open') {
      color = '#C80000'.ConvertHextoColor();
    } else if (value == 'solved') {
      color = Colors.grey;
    } else if (value == 'new') {
      color = '#B9B811'.ConvertHextoColor();
    } else if (value == 'pending') {
      color = '#15BDE9'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }
}
