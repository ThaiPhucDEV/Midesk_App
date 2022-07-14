import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/ticket/detail_ticket.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_details_ticket.dart';
import 'package:path/path.dart';

Color colors = const Color.fromARGB(255, 167, 167, 167);

class ItemTicket extends StatefulWidget {
  ItemTicket({
    Key? key,
    required this.ticket,
  }) : super(key: key);

  final Ticket ticket;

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
  Widget build(BuildContext context) {
    widget.ticket.getTicketsDetail = GetTicketDetail.fakeDataDetail;
    // double c_width = MediaQuery.of(context).size.width * 0.5;
    return ValueListenableBuilder<bool>(
        valueListenable: isVisible,
        builder: (_, value, child) => InkWell(
            onLongPress: () {
              isVisible.value = !value;

              // kiểm tra value == false vì sau khi onPress value trong hàm này chưa đổi
              if (value == false) {
                context.read<TicketBloc>().selected.add(widget.ticket);

                // BlocProvider.of<TicketBloc>(context).add(onLoadingTicket());
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
              }
              context.read<TicketBloc>().add(onLoadingTicket());
            },
            onTap: () {
              if (context.read<TicketBloc>().selected.isEmpty) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => DetailTicketScreen(
                              itemTicket: widget.ticket,
                            )));
                setState(() {
                  isCount = isCount + 1;
                });
              }

              // nếu selected không chứa ticket và selected không rỗng
              if (!context
                      .read<TicketBloc>()
                      .selected
                      .contains(widget.ticket) &&
                  context.read<TicketBloc>().selected.isNotEmpty) {
                context.read<TicketBloc>().selected.add(widget.ticket);
                isVisible.value = true;
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
                context.read<TicketBloc>().add(onLoadingTicket());
                isVisible.value = false;
              }

              print('danh sách đang đc chọn');
              print(context.read<TicketBloc>().selected);
            },
            child: value == false
                ? _buildBody(context)
                : _buildBodyDelete(context)));
  }

  _buildBody(BuildContext context) {
    // SizeExtension().init(context);
    // double? text = SizeExtension.textSize(10.0);

    return Container(
      margin: const EdgeInsets.all(5.0),
      decoration: BoxDecoration(
        border: Border.all(width: 0.25),
        borderRadius: const BorderRadius.all(
            Radius.circular(5.0) //                 <--- border radius here
            ),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(
              widget.ticket.title.toString().substring(0, 1),
              style: const TextStyle(color: Colors.white),
            )),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(left: kDefaultPaddingScale + 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    flex: 1,
                    child: CircleAvatar(
                        radius: 18.0,
                        backgroundColor: Colors.blue,
                        child: Text(
                          widget.ticket.title.toString().substring(0, 1),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        )),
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
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5.0),
                            child: Text(
                              '${widget.ticket.createby} ', // '#${widget.ticket.requester} ',
                              maxLines: 1,
                              style: TextStyle(
                                  color: '#69BC86'.ConvertHextoColor(),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.0),
                            ),
                          ),
                          SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('#${widget.ticket.id} ',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: '#9E9E9E'.ConvertHextoColor(),
                                        fontSize: 14.0)),
                                Text(
                                  '${formatTime(DateTime.now())}',
                                  style: TextStyle(color: colors),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
                Row(
                  children: [
                    Expanded(
                      flex: 8,
                      child: Container(
                        padding: EdgeInsets.all(5.0),
                        child: Text(
                          '${widget.ticket.title}',
                          maxLines: 3,
                          style: TextStyle(fontSize: 16.0),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(),
                      flex: 2,
                    )
                  ],
                ),
                Container(
                  padding: EdgeInsets.only(left: 5.0, top: 5.0),
                  // width: c_width,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 7,
                        child: Text(
                            widget.ticket.getTicketsDetail![0].content
                                .toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors, fontSize: 14.0)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 3.0),
                          color: buildColor(context),
                          child: Center(
                              child: Text(
                            '${widget.ticket.status}',
                            style:
                                TextStyle(color: Colors.white, fontSize: 13.0),
                          )),
                        ),
                      )
                    ],
                  ),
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
              Container(
                height: 20.0,
                width: 50.0,
                color: Colors.red,
                child: Center(
                    child: Text(
                  '${widget.ticket.status}',
                  style: const TextStyle(color: Colors.white),
                )),
              )
            ],
          ),
        )
      ]),
    );
  }

  _buildBodyDelete(BuildContext context) {
    // SizeExtension().init(context);
    // double? text = SizeExtension.textSize(10.0);
    return Container(
      padding: EdgeInsets.all(15.0),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(15.0)),
            // color: '#F2F2F2'.ConvertHextoColor(),
            color: Color.fromARGB(255, 210, 209, 209)),
        padding: const EdgeInsets.symmetric(
            horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
        child: Row(children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    flex: 1,
                    child: CircleAvatar(
                        backgroundColor: Colors.grey[100],
                        child: const Icon(
                          Icons.check,
                          color: Colors.green,
                        )),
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
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5.0),
                            child: Text(
                              '${widget.ticket.createby} ', // '#${widget.ticket.requester} ',
                              maxLines: 1,
                              style: TextStyle(
                                  color: '#69BC86'.ConvertHextoColor(),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.0),
                            ),
                          ),
                          SizedBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('#${widget.ticket.id} ',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: '#9E9E9E'.ConvertHextoColor(),
                                        fontSize: 14.0)),
                                Text(
                                  '${formatTime(DateTime.now())}',
                                  style: TextStyle(color: colors),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
                Row(
                  children: [
                    Expanded(
                      flex: 8,
                      child: Container(
                        padding: EdgeInsets.all(5.0),
                        child: Text(
                          '${widget.ticket.title}',
                          maxLines: 3,
                          style: TextStyle(fontSize: 16.0),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(),
                      flex: 2,
                    )
                  ],
                ),
                Container(
                  padding: EdgeInsets.only(left: 5.0, top: 5.0),
                  // width: c_width,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 7,
                        child: Text(
                            widget.ticket.getTicketsDetail![0].content
                                .toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors, fontSize: 14.0)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 3.0),
                          color: buildColor(context),
                          child: Center(
                              child: Text(
                            '${widget.ticket.status}',
                            style:
                                TextStyle(color: Colors.white, fontSize: 13.0),
                          )),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ]),
      ),
    );
  }

  buildColor(BuildContext context) {
    Color color;
    var value = widget.ticket.status.toString();
    if (value == 'Open') {
      color = '#C80000'.ConvertHextoColor();
    } else if (value == 'Done') {
      color = Colors.grey;
    } else if (value == 'New') {
      color = '#FFC122'.ConvertHextoColor();
    } else if (value == 'Pending') {
      color = '#15BDE9'.ConvertHextoColor();
    } else {
      color = Colors.green;
    }
    return color;
  }

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy').format(time);
      return dateString;
    }
    return 'n/a';
  }
}
