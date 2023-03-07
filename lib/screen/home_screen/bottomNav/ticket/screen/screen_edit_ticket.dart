import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/action/actionStatus.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/utils/funtion_common.dart';

import 'package:midesk/accessories/size/scale_size.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../utils/app_string.dart';
import '../item_ticket/item_tag.dart';

class ScreenEditTicket extends StatefulWidget {
  ScreenEditTicket({Key? key, required this.ticket}) : super(key: key);
  Ticketdetail ticket;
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

  final _status = [
    AppString.textNew,
    AppString.textOpen,
    AppString.textPending,
    AppString.textSolved
  ];
  final List<Color> _colorStatus = [
    kNewStatus,
    kOpenStatus,
    kPendingStatus,
    kSolvedStatus
  ];
  @override
  Widget build(BuildContext context) {
    final _dbStatus = ValueNotifier<String>(widget.ticket.status);

    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        if (state.ticketstatus == TicketDetailStatus.success) {
          return ValueListenableBuilder(
            valueListenable: _dbStatus,
            builder: (context, value, child) {
              return Scaffold(
                  appBar: AppBar(
                    elevation: 0,
                    backgroundColor: kAppBar,
                    title: _buildAppBar(context, value),
                    leading: IconButton(
                      icon: const Icon(
                        Icons.keyboard_backspace_rounded,
                        color: kWhiteColor,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  body: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 15.0, horizontal: 20.0),
                            child: TextFormField(
                              style: TextStyle(fontWeight: FontWeight.w500),
                              minLines: 1,
                              controller: _controllerTitle,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              action.actionshowDialog(
                                  context,
                                  AppString.textStatus,
                                  action.buildItemStatus(context, _status,
                                      _colorStatus, _dbStatus));
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0, vertical: 12.0),
                              child: value == ''
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: SizeExtension.maxWidth * 0.25,
                                          child: const Text(
                                            AppString.textStatus,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        ItemStatusDetail(
                                            selectedRadioStatus:
                                                widget.ticket.status)
                                      ],
                                    )
                                  : Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          child: const Text(
                                            AppString.textStatus,
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.25,
                                        ),
                                        ItemStatusDetail(
                                            selectedRadioStatus:
                                                value.toString())
                                      ],
                                    ),
                            ),
                          ),
                          _buildItemAction(
                              AppString.textPriority,
                              ItemPriority(
                                  selectedRadioPriority:
                                      widget.ticket.priority.toString())),
                          _buildItemAction(
                              AppString.textAssignee,
                              Text(
                                //     '${widget.ticket.createby}',
                                widget.ticket.getTicketAssign.fullname
                                    .toString(),
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              )),
                          _buildItemAction(
                              AppString.textCategory,
                              Text(
                                  functionCommon.textCategory([
                                    // if (state.ticket.getTicketCategory
                                    //     .childrenLevel1.name.isNotEmpty)
                                    state.ticket.getTicketCategory
                                        .childrenLevel1.name,
                                    // if (state.ticket.getTicketCategory
                                    //     .childrenLevel2.name.isNotEmpty)
                                    state.ticket.getTicketCategory
                                        .childrenLevel2.name,
                                    if (state.ticket.getTicketCategory
                                        .childrenLevel3.name.isNotEmpty)
                                      state.ticket.getTicketCategory
                                          .childrenLevel3.name,
                                  ],state),
                                  style: TextStyle(color: Colors.grey))),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 20.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      child: const Text(
                                        AppString.textTag,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      width: MediaQuery.of(context).size.width *
                                          0.25,
                                    ),
                                    if (widget.ticket.tags == [])
                                      const Text('tags null data'),
                                    Expanded(
                                      child: widget.ticket.tags != []
                                          ? SizedBox(
                                              height: 30.0,
                                              // child: ListView.builder(
                                              //   scrollDirection:
                                              //       Axis.horizontal,
                                              //   physics:
                                              //       const ClampingScrollPhysics(),
                                              //   itemBuilder: (context, index) =>
                                              //       ItemTag(index: ,
                                              //           state: state,
                                              //           itemtag: widget.ticket
                                              //               .tags[index].name),
                                              //   itemCount:
                                              //       widget.ticket.tags.length,
                                              //   shrinkWrap: true,
                                              // )

                                              //  width: MediaQuery.of(context).size.width * 0.4
                                            )
                                          : Text('-'),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(top: 8.0),
                                  child: Divider(
                                    thickness: 1,
                                  ),
                                )
                              ],
                            ),
                          ),
                          _buildItemAction(AppString.textLabel,
                              Text('${widget.ticket.getTicketLabel.name}')),
                        ]),
                  ));
            },
          );
        }
        return Text('');
      },
    );
  }

  _buildColorBackground(dynamic color, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5.0),
      child: Center(
          child: Text(
        title,
        style: const TextStyle(color: Colors.red),
      )),
    );
  }

  _buildItemAction(String title, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 20.0),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: SizeExtension.maxWidth * 0.25,
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              Flexible(child: value)

              //  width: MediaQuery.of(context).size.width * 0.4
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Divider(
              thickness: 1,
            ),
          )
        ],
      ),
    );
  }

  _buildAppBar(BuildContext context, Object? value) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.07,
      child: Container(
        color: kAppBar,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Align(
                child: Text(
                  AppString.textEditTicket,
                  style: TextStyle(
                      fontSize: textMedium,
                      fontWeight: FontWeight.w500,
                      color: kWhiteColor),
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
                    color: kWhiteColor,
                    width: 22.0,
                  ),
                  onTap: () {
                    // ticketDetailCubit.updateTicketCubit(
                    //     data: value.toString(), id: widget.ticket.id);
                    // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    //     behavior: SnackBarBehavior.floating,
                    //     content: Text(AppString.textUpdateSuccess +
                    //         "\t" +
                    //         AppString.textTicket +
                    //         "\t" +
                    //         widget.ticket.ticketId.toString())));
                    // Navigator.pop(context);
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
