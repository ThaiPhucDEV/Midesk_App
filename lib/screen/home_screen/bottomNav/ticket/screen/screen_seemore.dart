// ignore_for_file: sort_child_properties_last, use_build_context_synchronously, prefer_const_constructors, avoid_returning_null_for_void

import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/debounce.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/navigation/router.dart';
import '../../../../../accessories/size/scale_size.dart';
import '../../../../../accessories/size/size.dart';
import '../../../../../action/actionStatus.dart';
import '../../../../../model/home/contacts/ticket_contact.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/date_common.dart';
import '../../../../../utils/funtion_common.dart';
import '../../../../../utils/preference_utils.dart';
import '../../../../navigation/Argument/agrument.dart';
import '../item_ticket/item_tag.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({
    required this.id,
    this.checkPer,
    Key? key,
  }) : super(key: key);
  // Ticketdetail ticket;
  String id;
  bool? checkPer;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  late final TicketDetailCubit cubit;
  var action = actionChangeStatus();
  final auth = Authorize();
  Debouncer timer = Debouncer();
  ScrollController scrollBar = ScrollController();

  @override
  void initState() {
    super.initState();
    auth.init(locator.get<UserLocator>().getUserMap());
    cubit = BlocProvider.of<TicketDetailCubit>(context);
    cubit.initSeemore(widget.id.toString()); // or cái ở dưới
    // cubit.fetchTicket(id: widget.id.toString()).then((value) =>
    //     cubit.getLabelsCubit().then((value) => cubit.getTagsCubit()));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    timer.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_backspace_rounded,
                color: kWhiteColor),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: BlocBuilder<TicketDetailCubit, TicketDetailState>(
            builder: (context, state) {
              return _buildAppBar(context, state);
            },
          ),
        ),
        body: buildBody(context));
  }

  showLoadingIndicator(String text) {
    return Stack(children: [
      Container(
        alignment: Alignment.center,
        height: 200,
        width: 200,
      ),
      AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0))),
        backgroundColor: Colors.black87,
        content: SizedBox(
          width: 200,
          height: 200,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 10.0),
            Text(text, style: const TextStyle(color: Colors.white))
          ]),
        ),
      )
    ]);
  }

  buildBody(BuildContext context) {
    SizeExtension().init(context);
    return BlocConsumer<TicketDetailCubit, TicketDetailState>(
        listenWhen: (previous, current) {
      return current.ticketstatus == StatusDetail.exitsTagLabel;
    }, listener: (context, state) {
      if (state.ticketstatus == StatusDetail.exitsTagLabel) {
        timer.run(() {
          showDialog(
              context: context,
              builder: (contextt) {
                return AlertDialog(
                    actions: [
                      TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text(AppString.btnOK))
                    ],
                    title: const Text('Update Failed!'),
                    content: SizedBox(
                      height: 50,
                      width: 200,
                      child: Center(
                        child: Text(
                          state.mess,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ));
              });
        }, milisecon: 50);
      }
    }, builder: (context, state) {
      if (state.ticketstatus == StatusDetail.loading) {
        return LoadingShimmer.loadingShimmer(type: TypeLoading.seemoreTicket);
      }
      if (state.ticketstatus == StatusDetail.failure) {
        return Center(
          child: Text(
            state.mess,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      // if (state.ticketstatus == StatusDetail.success) {
      //   return buidSuccess(state, context);
      // }
      if (state.ticketstatus == StatusDetail.success) {
        return buidSuccess(state, context);
      }

      return Stack(
        children: [
          buidSuccess(state, context),
          if (state.ticketstatus == StatusDetail.loadingImage)
            loadingWidget(title: translation(context).loading),
          if (state.ticketstatus == StatusDetail.loadingData)
            Scaffold(
              backgroundColor: Color.fromARGB(179, 17, 16, 16),
              body: Center(
                child: Container(
                  height: 200,
                  width: 300,
                  child: Dialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 22.0),
                      child: ItemLoading(title: ''),
                    ),
                  ),
                ),
              ),
            )
        ],
      );
      // return LoadingShimmer.loadingShimmer(type: TypeLoading.seemoreTicket);
    });
  }

  buidSuccess(TicketDetailState state, BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10.0,
            ),
            const SizedBox(
              height: 10.0,
            ),
            Row(
              children: [
                Expanded(
                    child: itemRow(
                        text: AppString.textTag,
                        widget: state.ticket.tags.isNotEmpty
                            ? SizedBox(
                                height: 60.0,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 5.0),
                                        child: ItemTag(
                                            isDeleted: state.ticket.isDeleted,
                                            checkPer: auth.IsEdit('timeline'),
                                            id: widget.id.toString(),
                                            state: state,
                                            tagg: state.ticket.tags[index],
                                            idTag:
                                                state.ticket.tags[index].idTag,
                                            itemtag:
                                                state.ticket.tags[index].name));
                                  },
                                  itemCount: state.ticket.tags.length,
                                  shrinkWrap: true,
                                ),
                              )
                            : const Text('-'))),
                IconButton(
                    onPressed: state.ticket.isDeleted == 0
                        ? () {
                            if (widget.checkPer!) {
                              //blocprovider.value
                              action.actionshowDialogTag(
                                  context, AppString.textTag);
                            }
                          }
                        : null,
                    icon: const Icon(
                      Icons.add,
                      size: 15,
                      color: k9E9E9E,
                    ))
              ],
            ),
            Row(children: [
              Expanded(
                  child: itemRow(
                      text: AppString.textLabel,
                      widget: state.ticket.getTicketLabel.name.isNotEmpty
                          ? GestureDetector(
                              onTap: state.ticket.isDeleted == 0
                                  ? () async {
                                      if (widget.checkPer!) {
                                        // ignore: use_build_context_synchronously
                                        if (state.selectedLabels.isNotEmpty) {
                                          cubit.removeLabels();
                                        }
                                        // ignore: use_build_context_synchronously
                                        // action.actionshowDialogLabel(context,
                                        //     AppString.textLabel, data, state);
                                        List<NestedMenuItem> data =
                                            await cubit.getLabelsCubit();
                                        List<NestedMenuItem> nestedMenuItems =
                                            data;

                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return NestedMenuPage(
                                              menuItems: nestedMenuItems,
                                              cubit: state,
                                            );
                                          },
                                        );
                                      }
                                    }
                                  : null,
                              child: InputChip(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: Colors.green,
                                  deleteIconColor: kWhiteColor,
                                  onDeleted: state.ticket.isDeleted == 0
                                      ? () async {
                                          if (widget.checkPer!) {
                                            if (state
                                                .selectedLabels.isNotEmpty) {
                                              cubit.removeLabels();
                                            }
                                            List<NestedMenuItem> data =
                                                await cubit.getLabelsCubit();
                                            List<NestedMenuItem>
                                                nestedMenuItems = data;
                                            // ignore: use_build_context_synchronously
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return NestedMenuPage(
                                                  menuItems: nestedMenuItems,
                                                  cubit: state,
                                                );
                                              },
                                            );
                                          }
                                        }
                                      : () => null,
                                  label: Text(state.ticket.getTicketLabel.name,
                                      style:
                                          const TextStyle(color: kWhiteColor))),
                            )
                          : const Text('-'))),
              state.ticket.getTicketLabel.name.isEmpty
                  ? IconButton(
                      onPressed: state.ticket.isDeleted == 0
                          ? () async {
                              if (widget.checkPer!) {
                                if (state.selectedLabels.isNotEmpty) {
                                  cubit.removeLabels();
                                }
                                await handleCallAPI(context, state);
                              }
                            }
                          : null,
                      icon: const Icon(
                        Icons.add,
                        size: 15,
                        color: k9E9E9E,
                      ))
                  : Container()
            ]),
            Text(translation(context).linkTicket,
                style: TextStyle(
                    fontSize: textSmall, fontWeight: FontWeight.bold)),
            state.ticket.ticketLink.getListTicketLink.isEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: Text('-\t${translation(context).linkTicketEmpty}'),
                  )
                : Container(
                    padding: EdgeInsets.only(top: 10.0),
                    height: MediaQuery.of(context).size.width * 0.8,
                    width: MediaQuery.of(context).size.width - 20,
                    child: Scrollbar(
                      controller: scrollBar,
                      isAlwaysShown: true,
                      child: ListView(
                        padding: EdgeInsets.only(top: 10.0),
                        controller: scrollBar,
                        // padding: EdgeInsets.zero,
                        children: [
                          for (var i
                              in state.ticket.ticketLink.getListTicketLink)
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                    context, RoutePaths.screen_ticketDetail,
                                    arguments: ArgDetailTicket(id: i.id));
                                // cubit.fetchTicket(id: i.id.toString(), refresh: true);
                              },
                              child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.0, vertical: 4.0),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 5.0),
                                    padding: const EdgeInsets.all(10.0),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            width: 0.5, color: Colors.grey),
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(8.0))),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                            padding: const EdgeInsets.only(
                                                right: 0.0),
                                            child: CircleAvatar(
                                                maxRadius: 16,
                                                backgroundColor: Colors.blue,
                                                child: Text(
                                                    i.title[0] == '['
                                                        ? i.title[1]
                                                        : i.title[0],
                                                    // i.requesterInfo.fullname[0]
                                                    //     .toUpperCase(),
                                                    style: const TextStyle(
                                                        color: kWhiteColor)))),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              right: 00.0),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Container(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              0.45,
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 5.0,
                                                          vertical: 3.0),
                                                      // color: kBackGroundItemMerge,
                                                      child: Text(
                                                        "[${i.ticketId}] ${i.title}",
                                                        style: TextStyle(
                                                          fontSize: textSmall,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),

                                                    // const SizedBox(width: 14.0),
                                                    // Padding(
                                                    //   padding: const EdgeInsets.only(
                                                    //       left: 10.0),
                                                    //   child: GestureDetector(
                                                    //     onTap: () {
                                                    //       // widget.onTap();
                                                    //     },
                                                    //     child: const Icon(
                                                    //         Icons.check_circle,
                                                    //         color: Colors.green),
                                                    //   ),
                                                    // ),
                                                  ],
                                                ),
                                                Container(
                                                    // width: 250,
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 4.0,
                                                            bottom: 4.0),
                                                    child: Text(
                                                      '\t\t${translation(context).clickSeeDetails}',
                                                      style: TextStyle(
                                                          fontSize: 12.0,
                                                          color:
                                                              Colors.grey[400]),
                                                    )
                                                    // i.getTicketsDetail.isEmpty
                                                    //
                                                    //     ? const SizedBox()
                                                    //     : Text(
                                                    //         i.getTicketsDetail.last
                                                    //                     .content ==
                                                    //                 ""
                                                    //             ? i.getTicketsDetail.last
                                                    //                 .contentSystem
                                                    //             : i.getTicketsDetail.last
                                                    //                 .content,
                                                    //         maxLines: 1,
                                                    //         style: TextStyle(
                                                    //             color: Colors.grey,
                                                    //             fontSize: textMini)),
                                                    ),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                        decoration: BoxDecoration(
                                                            color: buildColor(
                                                                i.status),
                                                            border: Border.all(
                                                                width: 0.5,
                                                                color: Colors
                                                                    .black26),
                                                            borderRadius:
                                                                const BorderRadius.all(
                                                                    Radius.circular(
                                                                        8.0))),
                                                        padding: const EdgeInsets.symmetric(
                                                            vertical: 3.0,
                                                            horizontal: 6.0),
                                                        child: Text(
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                            FunctionCommon.titleStatus(i.status)
                                                                .toUpperCase(),
                                                            style: const TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 10.0))),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 5.0,
                                                              left: 5.0),
                                                      child: Container(
                                                          decoration: BoxDecoration(
                                                              border: Border.all(
                                                                  color: Colors
                                                                      .black26),
                                                              borderRadius:
                                                                  const BorderRadius.all(
                                                                      Radius.circular(
                                                                          8.0))),
                                                          padding:
                                                              const EdgeInsets
                                                                      .symmetric(
                                                                  vertical: 0.0,
                                                                  horizontal:
                                                                      1.0),
                                                          child: colorPriotiry(
                                                              null)),
                                                    ),
                                                    Container(
                                                        decoration: BoxDecoration(
                                                            borderRadius:
                                                                const BorderRadius.all(
                                                                    Radius.circular(
                                                                        8.0)),
                                                            border: Border.all(
                                                                color: Colors
                                                                    .black26,
                                                                width: 1.0)),
                                                        padding: const EdgeInsets
                                                                .symmetric(
                                                            vertical: 3.0,
                                                            horizontal: 6.0),
                                                        child: Text(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            "-",
                                                            // "${i.channel}",
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .black26,
                                                                fontSize: 10.0))),
                                                  ],
                                                ),

                                                // const Text("Từ: Thảo - 23/06/2022 11:30pm",
                                                //     style: TextStyle(fontSize: 12.0, fontStyle: FontStyle.italic))
                                              ]),
                                        ),
                                        SizedBox(width: 30),
                                        Container(
                                          padding: EdgeInsets.only(top: 5),
                                          width: 40,
                                          child: Text(
                                              style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 11.0),
                                              maxLines: 2,
                                              textAlign: TextAlign.end,
                                              (DateCommon.readTimestamp(
                                                  i.datecreate.toInt()))),
                                        ),
                                      ],
                                    ),
                                  )),
                            )
                        ],
                      ),
                    ),
                  )
          ],
        ),
      ),
    );
  }

  Color buildColor(String data) {
    Color color;
    var input = data.toString();
    if (input == 'Open' || input == 'open') {
      color = kOpenStatus;
    } else if (input == 'Closed' || input == 'closed') {
      color = kSolvedStatus;
    } else if (input == 'New' || input == 'new') {
      color = kNewStatus;
    } else if (input == 'Pending' || input == 'pending') {
      color = kPendingStatus;
    } else {
      color = kSolvedStatus;
    }
    return color;
  }

  Widget colorPriotiry(int? data) {
    return Column(
      children: [
        // if (widget.priority == 0)
        //   item(value: 'asds', color: '#fff000'.ConvertHextoColor())
        // else
        if (data == 4)
          item(value: 'Low', color: kLowPriority)
        else if (data == 3)
          item(value: 'Normal', color: kNormalPriority)
        else if (data == 2)
          item(value: 'High', color: kHighPriority)
        else if (data == 1)
          item(value: 'Urgent', color: kUrgentPriority)
        else if (data == -1)
          item(value: '-', color: kGreyText)
        else
          item(value: '', color: kGreyText)
      ],
    );
  }

  Widget item({required String value, required Color? color}) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(FunctionCommon.titlePriority(value),
            style: TextStyle(color: color, fontSize: 10.0)));
  }

  bool checkCall = false;

  Future<void> handleCallAPI(
      BuildContext context, TicketDetailState state) async {
    if (checkCall == false) {
      try {
        checkCall = true;
        List<NestedMenuItem> data = await cubit.getLabelsCubit();
        List<NestedMenuItem> nestedMenuItems = data;
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return BlocProvider.value(
              value: cubit,
              child: NestedMenuPage(
                menuItems: nestedMenuItems,
                cubit: state,
              ),
            );
          },
        );
      } finally {
        checkCall = false;
      }
    }

    // ignore: use_build_context_synchronously
    // action.actionshowDialogLabel(context, AppString.textLabel, data, state,
    //     parent: 0);
  }
  // ignore: use_build_context_synchronously

  _buildLinkTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, Color color) {
    return Container(
      decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
          color: kEBEBEB),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.12,
                color: color,
                child: DefaultTextStyle(
                  style: const TextStyle(),
                  child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Center(
                      child: Text(
                        status,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12.0),
                      ),
                    ),
                  ),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  id,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  minutes,
                  style: const TextStyle(
                      fontStyle: FontStyle.italic, fontSize: 12.0),
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              title,
              style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  color: kBlackColor),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: Text(action, style: const TextStyle(color: kBlackColor)),
              ),
              Text(nameAssignee,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, color: k242424))
            ],
          )
        ]),
      ),
    );
  }

  String getTitle(String data) {
    switch (data) {
      case "Label":
        return translation(context).label;
      default:
        return 'Tag';
    }
  }

  itemRow({required String text, required Widget widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTitle(text),
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5.0),
            child: widget,
          ),
        ],
      ),
    );
  }

  _buildAppBar(BuildContext context, TicketDetailState state) {
    return Column(
      children: [
        Container(
          color: kAppBar,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.07,
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    translation(context).seemore + "\t${state.ticket.ticketId}",
                    // 'Properties',
                    style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                        color: kWhiteColor),
                  ),
                ),
              ),
              Expanded(flex: 1, child: SizedBox())
            ],
          ),
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 10.0),
        //   child: Container(
        //       decoration: BoxDecoration(
        //     border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
        //   )),
        // )
      ],
    );
  }
}
