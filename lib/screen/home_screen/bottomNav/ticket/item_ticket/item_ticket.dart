import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:html/parser.dart';

import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:midesk/utils/datemonth_language.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../model/user/User.dart';
import '../../../../../utils/preference_utils.dart';
import '../../../../navigation/Argument/agrument.dart';
import '../screen/screen_newTicket.dart';

Color colors = const Color.fromARGB(255, 167, 167, 167);

class ItemTicket extends StatefulWidget {
  ItemTicket(
      {Key? key,
      required this.indexx,
      required this.ticket,
      required this.contentSystem,
      required this.channel,
      required this.status,
      required this.fullnameContact,
      required this.type,
      required this.priority,
      required this.isDeleted,
      required this.title,
      required this.id,
      required this.hasView,
      required this.fullnameAssign,
      required this.ticketId,
      required this.content,
      required this.datecreate,
      this.longPress})
      : super(key: key);
  String ticket;
  String fullnameContact, title, content, contentSystem, type;
  String status, channel, fullnameAssign;
  int priority, id;
  int datecreate;
  int isDeleted;
  int? idcontact;
  bool hasView;
  VoidCallback? longPress;
  var ticketId;
  int indexx;
  @override
  State<ItemTicket> createState() => _ItemTicketState();
}

class _ItemTicketState extends State<ItemTicket>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  bool isvalueColor = false;
  late TicketsCubit _cubit;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  @override
  void initState() {
    super.initState();
  }

  var delete = "Your browser does not support the audio element";
  String _parseHtmlString(String htmlString) {
    var document = parse(htmlString.replaceAll(delete, ""));
    //var document = parse(htmlString);

    String parsedString =
        parse(document.body?.text ?? "null").documentElement?.text ?? "null2";

    return parsedString;
  }

  String date = '';
  @override
  Widget build(BuildContext context) {
    date = (DateCommon.readTimestamp(widget.datecreate.toInt())).substring(3);

    // print('aaw ${aa.substring(3)}');
    // var data = User.fromJson(userMap);
    // var id = data.data_user.agent_id;
    _cubit = context.read<TicketsCubit>();
    return InkWell(
        onTap: () {
          Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                  arguments: ArgDetailTicket(
                      index: widget.indexx,
                      id: widget.id,
                      isDeleted: widget.isDeleted))
              .then((e) {
            // setState(() {
            //   widget.hasview = isCount + 1;
            //   // _cubit.loadTicketBack(id: id);
            // });
            // _cubit.getTotalTicketcubit();
          });
        },
        onLongPress: widget.longPress,
        child: _buildBody(context));
  }

  splitString(String text) {
    final splitted = text.split(' ');
    var kq = splitted.first;
    if (kq.contains("(")) {
      return kq = "U";
    }
    var c = kq.substring(0, 1);
    return c;
  }

  _buildBody(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(builder: (context, state) {
      return Container(
          color: Colors.white,
          padding: const EdgeInsets.only(right: 10.0, left: 10.0),
          child: Column(
            children: [
              Container(
                // padding: const EdgeInsets.fromLTRB(6.0, 7.0, 10.0, 12.0),
                padding: const EdgeInsets.only(right: 10.0),
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          color: state.isPin && widget.indexx == 0
                              ? Colors.grey[350]
                              : Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: CircleAvatar(
                                    radius: 18.0,
                                    backgroundColor: Colors.blue,
                                    child: Text(
                                      splitString(widget.fullnameContact),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                                child: widget.hasView == false
                                                    ? Text(
                                                        "${[
                                                          widget.ticketId
                                                        ]} ${widget.title}",
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: textSmall,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      )
                                                    : Text(
                                                        [widget.ticketId]
                                                                .toString() +
                                                            widget.title
                                                                .toString(),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                            fontSize:
                                                                textMedium),
                                                      )),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 3.0),
                                              child: Text(
                                                DateMonthLanguage.getTitle(
                                                        TranslateMinHours
                                                            .getMonth((DateCommon
                                                                .readTimestamp(widget
                                                                    .datecreate
                                                                    .toInt())))) +
                                                    date,
                                                // DateCommon.readTimestamp(
                                                //     widget.datecreate.toInt()),
                                                style: TextStyle(
                                                    color: colors,
                                                    fontSize: 11.0),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 3.0),
                                            width: SizeExtension.screenWidth! /
                                                1.5,
                                            child: widget.hasView == false
                                                ? RichText(
                                                    text: TextSpan(
                                                      style:
                                                          DefaultTextStyle.of(
                                                                  context)
                                                              .style,
                                                      children: <TextSpan>[
                                                        TextSpan(
                                                            text:
                                                                "${translation(context).from} ",
                                                            style: const TextStyle(
                                                                // fontWeight:
                                                                //     FontWeight.bold,
                                                                fontSize: 12.0)),
                                                        TextSpan(
                                                            text:
                                                                '${widget.fullnameContact}',
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    12.0)),
                                                        TextSpan(
                                                            text: " ${translation(context).assignTo} "
                                                                .toLowerCase(),
                                                            style:
                                                                const TextStyle(
                                                                    fontSize:
                                                                        11.0)),
                                                        TextSpan(
                                                            text:
                                                                ' ${widget.fullnameAssign}',
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    12.0)),
                                                      ],
                                                    ),
                                                  )
                                                : RichText(
                                                    text: TextSpan(
                                                      style:
                                                          DefaultTextStyle.of(
                                                                  context)
                                                              .style,
                                                      children: <TextSpan>[
                                                        TextSpan(
                                                            text:
                                                                "${translation(context).from} ",
                                                            style: const TextStyle(
                                                                // fontWeight:
                                                                //     FontWeight.bold,
                                                                fontSize: 12.0)),
                                                        TextSpan(
                                                            text:
                                                                '${widget.fullnameContact}',
                                                            style: const TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    12.0)),
                                                        TextSpan(
                                                            text: " ${translation(context).assignTo} "
                                                                .toLowerCase(),
                                                            style:
                                                                const TextStyle(
                                                                    fontSize:
                                                                        11.0)),
                                                        TextSpan(
                                                            text:
                                                                '${widget.fullnameAssign}',
                                                            style: const TextStyle(
                                                                color:
                                                                    Colors.grey,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    12.0)),
                                                      ],
                                                    ),
                                                  )),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  flex: 6,
                                                  child: (widget.content
                                                              .isEmpty ||
                                                          widget.content == "")
                                                      ? Text(
                                                          _parseHtmlString(widget
                                                              .contentSystem),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                              color: colors,
                                                              fontSize:
                                                                  textMini))
                                                      : Text(
                                                          _parseHtmlString(
                                                              widget.content),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                              color: colors,
                                                              fontSize:
                                                                  textMini))),
                                              const Expanded(child: Text(''))
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 3.0),
                                      child: Row(
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 5.0),
                                              child: Container(
                                                  decoration: BoxDecoration(
                                                      color: buildColor(),
                                                      border: Border.all(
                                                          width: 0.5,
                                                          color:
                                                              Colors.black26),
                                                      borderRadius:
                                                          const BorderRadius.all(
                                                              Radius.circular(
                                                                  8.0))),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          vertical: 3.0,
                                                          horizontal: 6.0),
                                                  child: Text(
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      ScreenNewTicket.titleStatus(widget.status)
                                                          .toUpperCase(),
                                                      style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10.0))),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 5.0),
                                              child: Container(
                                                  decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color:
                                                              Colors.black26),
                                                      borderRadius:
                                                          const BorderRadius
                                                                  .all(
                                                              Radius.circular(
                                                                  8.0))),
                                                  padding: const EdgeInsets
                                                          .symmetric(
                                                      vertical: 0.0,
                                                      horizontal: 1.0),
                                                  child: colorPriotiry()),
                                            ),
                                            Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                            Radius.circular(
                                                                8.0)),
                                                    border: Border.all(
                                                        color: Colors.black26,
                                                        width: 1.0)),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 3.0,
                                                        horizontal: 6.0),
                                                child: Text(
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    "${widget.channel}",
                                                    style: const TextStyle(
                                                        color: Colors.black26,
                                                        fontSize: 10.0))),
                                          ]),
                                          widget.type == ""
                                              ? const SizedBox()
                                              : _buildItem(
                                                  widget.type.toString()),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                    ),
                  ],
                ),
              ),
            ],
          ));
    });
  }

  _buildItemChaCon(String type) {
    if (type == "parent") {
      return "CHA";
    } else if (type == "child") {
      return "CON";
    } else if (type == "link") {
      return "LINK";
    }
  }

  _buildItemLink() {
    return Padding(
      padding: const EdgeInsets.only(left: 5.0),
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(width: 0.5),
            color: kBackGroundItemLink,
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
            color: kBackGroundItemLink,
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
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(ScreenNewTicket.titlePriority(value),
            style: TextStyle(color: color, fontSize: 10.0)));
  }

  Widget colorPriotiry() {
    return Column(
      children: [
        // if (widget.priority == 0)
        //   item(value: 'asds', color: '#fff000'.ConvertHextoColor())
        // else
        if (widget.priority == 4)
          item(value: 'Low', color: kLowPriority)
        else if (widget.priority == 3)
          item(value: 'Normal', color: kNormalPriority)
        else if (widget.priority == 2)
          item(value: 'High', color: kHighPriority)
        else if (widget.priority == 1)
          item(value: 'Urgent', color: kUrgentPriority)
        else if (widget.priority == null)
          item(value: '-', color: kGreyText)
      ],
    );
  }

  Color buildColor() {
    Color color;
    var input = widget.status.toString();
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
}
