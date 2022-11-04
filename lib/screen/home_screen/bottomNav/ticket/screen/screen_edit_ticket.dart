import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../bloc/ticket_detail/ticket_detail_cubit.dart';
import '../item_ticket/item_tag.dart';

class ScreenEditTicket extends StatefulWidget {
  ScreenEditTicket({Key? key, required this.ticket}) : super(key: key);
  Data ticket;
  @override
  State<ScreenEditTicket> createState() => _ScreenEditTicketState();
}

class _ScreenEditTicketState extends State<ScreenEditTicket> {
  TextEditingController _controllerTitle = TextEditingController();
  var action = actionChangeStatus();
  late TicketDetailCubit ticketDetailCubit;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ticketDetailCubit = context.read<TicketDetailCubit>();

    _controllerTitle = TextEditingController(text: widget.ticket.title);
  }

  var _dbStatus = ValueNotifier<String>('');
  final _status = [
    "New",
    "Open",
    "Pending",
    "Solved",
  ];
  final _colorStatus = [
    '#B9B811'.ConvertHextoColor(),
    '#C80000'.ConvertHextoColor(),
    '#15BDE9'.ConvertHextoColor(),
    Colors.grey,
  ];
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        
        if (state is TicketDetailLoaded) {
          return ValueListenableBuilder(
            valueListenable: _dbStatus,
            builder: (context, value, child) {
              return Scaffold(
                  appBar: AppBar(
                    backgroundColor: '#69BC86'.ConvertHextoColor(),
                    title: _buildAppBar(context, value, state),
                    leading: IconButton(
                      icon: Icon(Icons.keyboard_backspace_rounded,
                          color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLineAppbar(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15.0, horizontal: 20.0),
                        child: TextFormField(
                          style: TextStyle(fontWeight: FontWeight.w500),
                          minLines: 1,
                          controller: _controllerTitle,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // _buildItemAction(
                              //   'Status',
                              //   ItemStatusDetail(
                              //       selectedRadioStatus: widget.ticket.status.toString()),
                              // ),
                              InkWell(
                                onTap: () {
                                  action.buildActionStatus(
                                      context,
                                      'Status',
                                      action.buildItemStatus(context, _status,
                                          _colorStatus, _dbStatus));
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Row(
                                    children: [
                                      value == ''
                                          ? Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Padding(
                                                  padding: EdgeInsets.only(
                                                      bottom: 8.0,
                                                      top: 3.0,
                                                      left: 13.0),
                                                  child: Text(
                                                    'Status',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 85.0),
                                                  child: ItemStatusDetail(
                                                      selectedRadioStatus:
                                                          widget.ticket.status
                                                              .toString()),
                                                )
                                              ],
                                            )
                                          : Container(
                                              padding: EdgeInsets.only(
                                                  bottom: 8.0,
                                                  top: 3.0,
                                                  left: 13.0),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width -
                                                  30,
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    padding: EdgeInsets.only(
                                                        bottom: 0.0),
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.3,
                                                    child: Text(
                                                      'Status',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ),
                                                  ItemStatusDetail(
                                                      selectedRadioStatus:
                                                          value.toString())
                                                  // Container(
                                                  //     color: buildColorStatus(
                                                  //         context, value),
                                                  //     padding: const EdgeInsets
                                                  //         .symmetric(
                                                  //       horizontal: 5.0,
                                                  //       vertical: 3.0,
                                                  //     ),
                                                  //     child: Text(
                                                  //         value.toString(),
                                                  //         textAlign:
                                                  //             TextAlign.center,
                                                  //         style: TextStyle(
                                                  //             color: Colors.white,
                                                  //             fontSize:
                                                  //                 textSmall)))
                                                  // ItemStatusCreated(
                                                  //     selectedRadioStatus:
                                                  //         selectedRadioStatus),
                                                ],
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ),
                              _buildItemAction(
                                  'Priority',
                                  ItemPriority(
                                      selectedRadioPriority:
                                          widget.ticket.priority.toString())),
                              _buildItemAction(
                                  'Assignee',
                                  Text(
                                    //     '${widget.ticket.createby}',
                                    widget.ticket.getTicketAssign.fullname
                                        .toString(),
                                    style: TextStyle(
                                      color: Colors.grey,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),
                              _buildItemAction(
                                  'Category',
                                  Container(
                                    width: 230.0,
                                    child: Text(
                                        functionCommon.textCategory(
                                          widget.ticket.getTicketCategory
                                              .childrenLevel1.name,
                                          widget.ticket.getTicketCategory
                                              .childrenLevel2.name,
                                          widget.ticket.getTicketCategory
                                              .childrenLevel3.name,
                                        ),
                                        style: TextStyle(color: Colors.grey)),
                                  )),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 12.0, horizontal: 20.0),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        SizedBox(
                                          child: Text(
                                            'Tag',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.3,
                                        ),
                                        if (widget.ticket.tags == [])
                                          Text('data'),
                                        Expanded(
                                          child: widget.ticket.tags != []
                                              ? Container(
                                                  height: 22.0,
                                                  width: 200.0,
                                                  child: ListView.builder(
                                                    scrollDirection:
                                                        Axis.horizontal,
                                                    physics:
                                                        ClampingScrollPhysics(),
                                                    itemBuilder: (context,
                                                            index) =>
                                                        ItemTag(
                                                            itemtag:
                                                                '${widget.ticket.tags[index].name}'),
                                                    itemCount: widget
                                                        .ticket.tags.length,
                                                    shrinkWrap: true,
                                                  )

                                                  //  width: MediaQuery.of(context).size.width * 0.4
                                                  )
                                              : Text('-'),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Divider(
                                        thickness: 1,
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              _buildItemAction('Label',
                                  Text('${widget.ticket.getTicketLabel.name}')),
                            ]),
                      )
                    ],
                  ));
            },
          );
        }
        return Text('data error');
      },
    );
  }

  _buildColorBackground(dynamic color, String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
      child: Center(
          child: Text(
        title,
        style: TextStyle(color: Colors.red),
      )),
    );
  }

  _buildItemAction(String title, Widget value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 20.0),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                width: MediaQuery.of(context).size.width * 0.3,
              ),
              value,
              //  width: MediaQuery.of(context).size.width * 0.4
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Divider(
              thickness: 1,
            ),
          )
        ],
      ),
    );
  }

  Container _buildLineAppbar() {
    return Container(
        decoration: BoxDecoration(
      border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
    ));
  }

  _buildAppBar(BuildContext context, Object? value, TicketDetailLoaded state) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.07,
      child: Container(
        color: '#69BC86'.ConvertHextoColor(),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Align(
                child: Text(
                  'Edit Ticket',
                  style: TextStyle(
                      fontSize: textMedium,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  child: SvgPicture.asset(
                    'assets/icon/send_icon.svg',
                    height: 22.0,
                    width: 22.0,
                  ),
                  onTap: () {
                    ticketDetailCubit.updateTicketCubit(
                        data: value.toString(), id: widget.ticket.id);
                    Navigator.pop(context);
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
