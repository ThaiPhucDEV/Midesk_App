import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:html/parser.dart';
import 'dart:math' as math;
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/date_common.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../utils/funtion_common.dart';
import '../../../../../utils/preference_utils.dart';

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
      required this.stringCategory,
      required this.hasView,
      required this.fullnameAssign,
      required this.ticketId,
      required this.content,
      required this.datecreate,
      this.longPress,
      this.types = const [],
      this.onTap,
      this.isSelectedData = false})
      : super(key: key);
  String ticket;
  String stringCategory;
  List<String> types;
  String fullnameContact, title, content, contentSystem, type;
  String status, channel, fullnameAssign;
  int priority, id;
  int datecreate;
  int isDeleted;
  int? idcontact;
  bool hasView;
  VoidCallback? longPress;
  VoidCallback? onTap;
  bool isSelectedData;
  var ticketId;
  int indexx;

  @override
  State<ItemTicket> createState() => _ItemTicketState();
}

class _ItemTicketState extends State<ItemTicket> with AutomaticKeepAliveClientMixin {
  List<String> types = ['parent', 'child'];

  @override
  bool get wantKeepAlive => true;
  bool isvalueColor = false;
  late TicketsCubit _cubit;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  var delete = "Your browser does not support the audio element";

  String _parseHtmlString(String htmlString) {
    var document = parse(htmlString.replaceAll(delete, ""));
    //var document = parse(htmlString);

    String parsedString = parse(document.body?.text ?? "null").documentElement?.text ?? "null2";

    return parsedString;
  }

  Widget _mainUI(bool isSelected, String name) {
    var data = widget.ticketId.toString();
    var data2 = widget.fullnameContact.length.toString();
    if (widget.isSelectedData) {
      return CircleAvatar(
        radius: 18.0,
        // isSelected ? Icons.check_box : Icons.check_box_outline_blank,
        backgroundColor: isSelected ? Colors.blue.withOpacity(1) : Colors.grey,
        child: const Icon(
          Icons.check,
          color: Colors.white,
        ),
      );
    } else {
      return CircleAvatar(
          radius: 18.0,
          // backgroundColor: Color(Random().nextInt(0xffffffff)).withOpacity(0.7),
          backgroundColor: renderColorAvatar(data2).withOpacity(0.7),
          child: Text(
            splitString(name),
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ));
    }
  }

  Color renderColorAvatar(String idTicket) {
    List<String> aa = idTicket.split('');
    String color = aa.last;
    switch (int.parse(color)) {
      case 0:
        return Colors.pinkAccent;
      case 1:
        return Colors.red;
      case 2:
        return Colors.green;
      case 3:
        return Colors.lime;
      case 4:
        return Colors.pink;
      case 5:
        return Colors.deepOrangeAccent;
      case 6:
        return Colors.blue;
      case 7:
        return Colors.indigo;
      case 8:
        return Colors.blueGrey;
      case 9:
        return Colors.purple;
      case 10:
        return Colors.brown;
      case 11:
        return Colors.redAccent;
      case 12:
        return Colors.cyan;
      case 13:
        return Colors.teal;
      case 14:
        return Colors.orangeAccent;
      case 15:
        return Colors.cyanAccent;
      case 16:
        return Colors.black26;
      case 17:
        return Colors.amber;
      case 18:
        return Colors.limeAccent;
      case 19:
        return Colors.purpleAccent;
      case 20:
        return Colors.greenAccent;
      default:
        return kThemeApp;
    }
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
        onTap: widget.onTap,
        // onTap: () {
        //   Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
        //           arguments: ArgDetailTicket(
        //               index: widget.indexx,
        //               id: widget.id,
        //               isDeleted: widget.isDeleted))
        //       .then((e) {
        //     // setState(() {
        //     //   widget.hasview = isCount + 1;
        //     //   // _cubit.loadTicketBack(id: id);
        //     // });
        //     // _cubit.getTotalTicketcubit();
        //   });
        // },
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

  // String mockDataCate = 'Khiếu nại/Thái độ phục vụ/Yêu cầu dịch vụ/Khiếu nại/Thái độ phục vụ/Yêu cầu dịch vụ';cate

  _buildBody(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(builder: (context, state) {
      return Container(
          decoration: const BoxDecoration(color: kWhiteColor),
          padding: const EdgeInsets.only(right: 18.0, left: 18.0, top: 12 / 2.0, bottom: 6.0),
          child: Column(
              // mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                    decoration: BoxDecoration(
                        boxShadow: [BoxShadow(blurRadius: 3, offset: Offset(0.0, 1.0), color: Colors.grey[350]!)],
                        color: state.isPin && widget.indexx == 0 ? Colors.grey[350] : Colors.white,
                        border: Border.all(width: 0.3, color: Colors.grey),
                        borderRadius: const BorderRadius.all(Radius.circular(8.0))),
                    padding: const EdgeInsets.only(left: 5.0, right: 10.0, top: 5.0),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8.0, left: 5.0),
                          child: _mainUI(widget.isSelectedData, widget.fullnameContact),
                        ),
                      ),
                      Expanded(
                          flex: 8,
                          child: Container(
                              //   width: MediaQuery.of(context).size.width * 0.75,
                              padding: const EdgeInsets.only(top: 10.0, left: 8.0, bottom: 8.0),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Container(
                                                  width: 14.0,
                                                  height: 14.0,
                                                  margin: const EdgeInsets.only(right: 4.0),
                                                  decoration: const BoxDecoration(
                                                    color: Colors.white,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: FunctionCommon().iconChannel(widget.channel, color: Colors.grey)),
                                              Flexible(
                                                flex: 3,
                                                child: Text(widget.fullnameContact,
                                                    // [widget.ticketId].toString() + widget.title.toString(),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 15, color: Colors.grey)),
                                              ),
                                              Flexible(
                                                child: Text(" ${widget.ticketId}",
                                                    // [widget.ticketId].toString() + widget.title.toString(),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 15, color: Colors.grey)),
                                              ),
                                            ]),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(left: 0.0),
                                        child: Text(
                                          (DateCommon.readTimestamp(widget.datecreate.toInt())),
                                          // DateCommon.readTimestamp(
                                          //     widget.datecreate.toInt()),
                                          style: TextStyle(color: colors, fontSize: 11.0),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0),
                                            // width: SizeExtension.screenWidth! / 1.5,
                                            child: Text(
                                              widget.title,
                                              // "${[widget.ticketId]} ${widget.title}",
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: 15, fontWeight: widget.hasView ? FontWeight.normal : FontWeight.bold),
                                            )
                                            // ? RichText(
                                            //     text: TextSpan(
                                            //       style: DefaultTextStyle.of(context).style,
                                            //       children: <TextSpan>[
                                            //         TextSpan(
                                            //             text: "${translation(context).from} ",
                                            //             style: const TextStyle(
                                            //                 // fontWeight:
                                            //                 //     FontWeight.bold,
                                            //                 fontSize: 12.0)),
                                            //         TextSpan(
                                            //             text: '${widget.fullnameContact}',
                                            //             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0)),
                                            //         TextSpan(
                                            //             text: " ${translation(context).assignTo} ".toLowerCase(),
                                            //             style: const TextStyle(fontSize: 11.0)),
                                            //         TextSpan(
                                            //             text: ' ${widget.fullnameAssign}',
                                            //             style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12.0)),
                                            //       ],
                                            //     ),
                                            //   )
                                            // : RichText(
                                            //     text: TextSpan(
                                            //       style: DefaultTextStyle.of(context).style,
                                            //       children: <TextSpan>[
                                            //         TextSpan(
                                            //             text: "${translation(context).from} ",
                                            //             style: const TextStyle(
                                            //                 // fontWeight:
                                            //                 //     FontWeight.bold,
                                            //                 fontSize: 12.0)),
                                            //         TextSpan(
                                            //             text: widget.fullnameContact,
                                            //             style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12.0)),
                                            //         TextSpan(
                                            //             text: " ${translation(context).assignTo} ".toLowerCase(),
                                            //             style: const TextStyle(fontSize: 11.0)),
                                            //         TextSpan(
                                            //             text: widget.fullnameAssign,
                                            //             style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12.0)),
                                            //       ],
                                            //     ),
                                            //   )
                                            ),
                                      ),
                                      Container(
                                          margin: const EdgeInsets.only(left: 14.0),
                                          decoration: BoxDecoration(
                                              color: buildColor(),
                                              border: Border.all(width: 0.5, color: buildColor()),
                                              borderRadius: const BorderRadius.all(Radius.circular(8.0))),
                                          padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
                                          child: Text(
                                              overflow: TextOverflow.ellipsis,
                                              FunctionCommon.titleStatus(widget.status).toUpperCase(),
                                              style: const TextStyle(color: Colors.white, fontSize: 8.0))),
                                    ],
                                  ),
                                  Row(children: [
                                    Expanded(
                                        flex: 6,
                                        child: (widget.content.isEmpty || widget.content == "")
                                            ? Text("${translation(context).assignTo}: ${widget.fullnameAssign}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: colors, fontSize: textMini))
                                            : Text("${translation(context).assignTo}: ${widget.fullnameAssign}",
                                                // Text(_parseHtmlString(widget.fullnameAssign),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: colors, fontSize: textMini))),
                                    const Expanded(child: Text(''))
                                  ])
                                ]),
                                const Divider(thickness: 0.5, height: 10.0),
                                Row(
                                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        Padding(
                                          padding: const EdgeInsets.only(right: 5.0),
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  border: Border.all(color: buildColorPri(), width: 0.5),
                                                  borderRadius: const BorderRadius.all(Radius.circular(8.0))),
                                              padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 1.0),
                                              child: colorPriotiry()),
                                        ),
                                        // Container(
                                        //     decoration: BoxDecoration(
                                        //         borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                                        //         border: Border.all(color: Colors.black26, width: 1.0)),
                                        //     padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 6.0),
                                        //     child: Text(
                                        //         overflow: TextOverflow.ellipsis,
                                        //         widget.channel,
                                        //         style: const TextStyle(color: Colors.black26, fontSize: 8.0))),
                                      ]),
                                      widget.types.isEmpty
                                          ? const SizedBox()
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [for (var i in widget.types) FunctionCommon().buildItem(i.toString())],
                                            ),
                                      itemCategory()
                                    ])
                              ])))
                    ]))
              ]));
    });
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
                  SvgPicture.asset('assets/icon/share-icon.svg', height: 10.0, width: 10.0),
                  const Padding(
                      padding: EdgeInsets.only(left: 2.0),
                      child: Text('CHA', style: TextStyle(fontSize: 10.0, fontWeight: FontWeight.bold)))
                ]))));
  }

  Widget item({required String value, required Color? color}) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(FunctionCommon.titlePriority(value), style: TextStyle(color: color, fontSize: 8.0)));
  }

  Widget itemCategory() {
    return widget.stringCategory == ""
        ? const SizedBox()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.0), border: Border.all(width: 0.3)),
            child: ConstrainedBox(
                constraints: BoxConstraints.loose(Size(110.0, 10.0)),
                child: Text(widget.stringCategory, style: const TextStyle(fontSize: 8.0), overflow: TextOverflow.ellipsis)));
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

  Color buildColorPri() {
    Color color;
    var input = widget.priority;

    if (input == 4) {
      color = kLowPriority;
    } else if (input == 3) {
      color = kNormalPriority;
    } else if (input == 2) {
      color = kHighPriority;
    } else if (input == 1) {
      color = kUrgentPriority;
    } else {
      color = kSolvedStatus;
    }
    return color;
  }
}
