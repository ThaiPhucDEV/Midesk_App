import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../components/text_customize.dart';
import '../../../navigation/router.dart';
import '../../home_screen.dart';
import 'component/shimmer.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key, required this.scrollController}) : super(key: key);

  ScrollController scrollController;
  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final authorize = Authorize();
  late TicketsCubit _cubit;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  var authPermission = Authorize();
  List<String> listTimePicker = ["Today", "1 week", "1 month"];
  @override
  void initState() {
    super.initState();
    searchAgentCubit = SearchAgentCubit(InitState());
    // valueTime = "Thời gian";
    var data = User.fromJson(userMap);
    print('data of Shared');
    print(data.toString());
    var id = data.data_user.agent_id;
    authPermission.init(userMap);
    _cubit = BlocProvider.of<TicketsCubit>(context);
    authorize.init(userMap);
    _cubit.initial(id);
    _cubit.initSocket();
    // _cubit.initLabelTag();
    FirebaseMessaging.onMessage.listen(handle);
    // _bloc.fetchTickets(id: id);
    widget.scrollController!.addListener(_scrollListener);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    // _cubit.dispose();
    widget.scrollController!.removeListener(_scrollListener);
  }

// ignore: prefer_typing_uninitialized_variables\

  void handle(RemoteMessage event) async {
    await Future.wait([_cubit.getTotalTicketcubit()]);
  }

  void _scrollListener() {
    print('it keeps scrolling');
    if (mounted) {
      print(widget.scrollController!.position.extentAfter);
      if (widget.scrollController!.position.pixels ==
          widget.scrollController!.position.maxScrollExtent) {
        var data = User.fromJson(userMap);
        var id = data.data_user.agent_id;
        _cubit.loadmoreTicket(id: id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    return BlocBuilder<TicketsCubit, TicketsState>(buildWhen: (prev, curr) {
      return curr.status == StateStatus.success;
    }, builder: (context, state) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: buildAppBar(state),
          backgroundColor: kAppBar,
          actions: [
            Visibility(
              visible: _cubit.departments.isNotEmpty,
              child: IconButton(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 8.0),
                  icon: SvgPicture.asset(
                    "assets/icon/filter.svg",
                    height: 20.0,
                    color: kWhiteColor,
                  ),
                  onPressed: () {
                    _valuestatus = null;
                    statusList = {};
                    _nameAssigneeSelected = null;
                    _nameRequesterSelected = null;
                    _valuepriority = null;
                    showDialogFilter();
                  }),
            )
          ],
        ),
        floatingActionButton: (authPermission.IsAdd('timeline'))
            ? FloatingActionButton(
                backgroundColor: Colors.green,
                onPressed: () {
                  ArgNewTicket data = ArgNewTicket();
                  Navigator.pushNamed<String>(
                          context, RoutePaths.screen_createTicket,
                          arguments: data)
                      .whenComplete(() => _cubit.loadTicketBack(id: id));
                },
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              )
            : null,
        body: BlocBuilder<TicketsCubit, TicketsState>(
          buildWhen: (prev, curr) {
            return curr.status == StateStatus.failureToken ||
                curr.status == StateStatus.loading ||
                curr.status == StateStatus.failure ||
                curr.status == StateStatus.success;
          },
          builder: (context, state) {
            if (state.status == StateStatus.failureToken) {
              return handleRefreshToken(state);
            }
            if (state.status == StateStatus.loading) {
              return LoadingShimmer.loadingShimmer(type: TypeLoading.ticket);
            }
            if (state.status == StateStatus.failure) {
              return Center(
                  child: Text(
                state.message,
                style: TextStyleCustom.dynamicLightTextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                    fontWeight: FontWeight.w300),
              ));
            }
            if (state.status == StateStatus.success) {
              print('SUCCESSSSS');
              return SafeArea(child: buildBody());
            }
            return LoadingShimmer.loadingShimmer(type: TypeLoading.ticket);
          },
        ),
        // body: NestedScrollView(
        //     floatHeaderSlivers: true,
        //     headerSliverBuilder: (context, innerBoxIsScrolled) {
        //       return <Widget>[
        //         SliverAppBar(
        //           floating: true,
        //           centerTitle: true,
        //           title: Item_DropDown(
        //               value: state.filter, value2: state.dataTotal),
        //         )
        //       ];
        //     },
        //     body: buildBody()),
      );
    });
  }

  buildAppBar(TicketsState state) {
    if (state.status == StateStatus.loading) {
      return const Text(
        AppString.textLoading,
        style: TextStyle(fontSize: 15.0, color: kWhiteColor),
      );
    }
    if (state.status == StateStatus.success) {
      return Item_DropDown(value: state.filter, value2: state.dataTotal);
    }
    if (state.status == StateStatus.failure) {
      return Item_DropDown(value: state.filter, value2: state.dataTotal);
    }
  }

  Set<String> statusList = {};
  String? valueTime;

  Widget buildCountAction(String nameCount, String? pathSvg, int count,
      int index, bool isSelected) {
    return GestureDetector(
      onTap: () {
        var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
        var user = User.fromJson(userMap);
        var id = user.data_user.agent_id;
        TicketsFilter filters;
        switch (index) {
          case 1:
            filters = TicketsFilter.created;
            break;
          case 2:
            filters = TicketsFilter.closed;
            break;
          case 3:
            filters = TicketsFilter.unassigned;
            break;
          case 4:
            filters = TicketsFilter.pending;
            break;
          default:
            filters = TicketsFilter.yourUnresolved;
            break;
        }

        BlocProvider.of<TicketsCubit>(context).changeTicketFilter(filters, id);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(8))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    (pathSvg != null)
                        ? SvgPicture.asset(
                            pathSvg,
                            width: 18,
                            height: 18,
                          )
                        : const SizedBox(
                            // width: 13,
                            // height: 13,
                            ),
                    const Padding(padding: EdgeInsets.only(right: 4)),
                    Text(
                      count.toString(),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Padding(padding: EdgeInsets.only(bottom: 4)),
              Text(
                nameCount,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: (isSelected) ? Colors.black : kThemeApp,
                    fontWeight:
                        (isSelected) ? FontWeight.bold : FontWeight.normal,
                    fontSize: (isSelected) ? 11 : 9),
              )
            ],
          )
        ],
      ),
    );
  }

  buildBody() {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<TicketsCubit, TicketsState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: MediaQuery.of(context).size.width,
                      height: 60,
                      padding: EdgeInsets.only(left: 8, right: 8),
                      color: kF4F4F4,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        // scrollDirection: Axis.horizontal,
                        children: [
                          buildCountAction(
                              "Unsolved",
                              null,
                              _cubit.unsolvedCount,
                              0,
                              TicketsCubit.valueFilterSelected ==
                                  TicketsFilter.yourUnresolved),
                          buildCountAction(
                              "New tickets",
                              'assets/icon/ticket_new.svg',
                              _cubit.newCount,
                              1,
                              TicketsCubit.valueFilterSelected ==
                                  TicketsFilter.created),
                          buildCountAction(
                              "Overdue",
                              'assets/icon/ticket_over_time.svg',
                              _cubit.closedCount,
                              2,
                              TicketsCubit.valueFilterSelected ==
                                  TicketsFilter.closed),
                          buildCountAction(
                              "Unassigned",
                              'assets/icon/ticket_not_assign.svg',
                              _cubit.notAssignCount,
                              3,
                              TicketsCubit.valueFilterSelected ==
                                  TicketsFilter.unassigned),
                          buildCountAction(
                              "Pending",
                              'assets/icon/ticket_pending.svg',
                              _cubit.pendingCount,
                              4,
                              TicketsCubit.valueFilterSelected ==
                                  TicketsFilter.pending),
                        ],
                      )),
                  if (authorize.IsViewDepartment('type'))
                    Container(
                      width: 150,
                      height: 30,
                      margin: const EdgeInsets.only(left: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Colors.grey,
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton2(
                              dropdownPadding: EdgeInsets.zero,
                              hint: const Text(
                                "Time",
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              dropdownDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              onChanged: (newValue) {
                                setState(() {
                                  valueTime = newValue.toString();
                                  _cubit.filter(
                                    valueTime,
                                    null,
                                    null,
                                    null,
                                    null,
                                    null,
                                  );
                                });
                              },
                              value: valueTime,
                              items: listTimePicker
                                  .map<DropdownMenuItem<String>>((value) {
                                return DropdownMenuItem(
                                  value: value,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        value,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      // if (value != listTimePicker.last)
                                      // const Divider()
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          )
                        ],
                      ),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        BlocProvider.of<TicketsCubit>(context)
                            .fetchTickets(refresh: true, id: id)
                            .whenComplete(() => _cubit.getTotalTicketcubit());
                      },
                      child: BlocBuilder<TicketsCubit, TicketsState>(
                        buildWhen: (prev, curr) {
                          return curr.status == StateStatus.failure ||
                              curr.status == StateStatus.failureToken ||
                              curr.status == StateStatus.loading ||
                              curr.status == StateStatus.success;
                        },
                        builder: (context, state) {
                          if (state.status == StateStatus.failure) {
                            return Center(
                                child: Text(
                              state.message,
                              style: TextStyleCustom.dynamicLightTextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w300),
                            ));
                          }
                          if (state.status == StateStatus.failureToken) {
                            return handleRefreshToken(state);
                          }
                          if (state.status == StateStatus.loading) {
                            return LoadingShimmer.loadingShimmer(
                                type: TypeLoading.ticket);
                            // return Stack(children: [
                            // _buildTicketsLoaded(state),
                            // loadingWidget(title: strings.textLoadingWait),
                            // ]);
                          }
                          if (state.status == StateStatus.success) {
                            return Container(
                              color: kWhiteColor,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: state.tickets.isNotEmpty
                                        ? ListView.builder(
                                            // physics: BouncingScrollPhysics(),
                                            padding: const EdgeInsets.only(
                                                top: 10.0),
                                            controller: widget.scrollController,
                                            itemBuilder: (context, index) {
                                              if (index ==
                                                  state.tickets.length) {
                                                if (state.canLoadmore) {
                                                  return const Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 8.0),
                                                    child: Align(
                                                        alignment:
                                                            Alignment.center,
                                                        child:
                                                            CircularProgressIndicator(
                                                          color: kThemeApp,
                                                        )),
                                                  );
                                                } else {
                                                  return Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10.0),
                                                      alignment:
                                                          Alignment.center,
                                                      child: const Text(
                                                        'No more ticket to load!',
                                                        style: TextStyle(
                                                            fontSize: 14.0,
                                                            color:
                                                                Colors.black54),
                                                      ));
                                                }
                                              }

                                              var item = state.tickets[index];
                                              return ItemTicket(
                                                  isDeleted: item.isDeleted,
                                                  indexx: index,
                                                  ticket: item.title,
                                                  channel: item.channel,
                                                  status: item.status,
                                                  fullnameAssign: item
                                                      .getTicketsAssign
                                                      .fullname,
                                                  fullnameContact: item
                                                      .requesterInfo.fullname,
                                                  type: item.type,
                                                  priority: item.priority,
                                                  title: item.title,
                                                  id: item.id,
                                                  ticketId: item.ticketId,
                                                  content: item
                                                      .getTicketsComment
                                                      .content,
                                                  contentSystem: item
                                                      .getTicketsComment
                                                      .contentSystem,
                                                  datecreate: item.dateupdate);
                                            },
                                            shrinkWrap: true,
                                            itemCount: state.tickets.length + 1,
                                          )
                                        : EmptyDataWidget(title: 'Empty list!'),
                                  )
                                ],
                              ),
                            );
                          }
                          return const Center(
                            child: Text('Failed'),
                          );
                          // return const Center(
                          //     child: Padding(
                          //   padding: EdgeInsets.symmetric(vertical: 8.0),
                          //   child: Align(
                          //       alignment: Alignment.center,
                          //       child: CircularProgressIndicator(
                          //         color: kThemeApp,
                          //       )),
                          // ));
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        )
      ],
    );
  }

  Center handleRefreshToken(TicketsState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(state.message),
          const SizedBox(
            height: 15.0,
          ),
          IconButton(
            icon: const Icon(Icons.replay),
            onPressed: () {
              Future.wait([
                _cubit.fetchTickets(refresh: true),
                _cubit.getTotalTicketcubit()
              ]);
            },
          )
        ],
      ),
    );
  }

  // _buildTicketsLoaded(TicketsState state) {
  //   return Container(
  //     color: kWhiteColor,
  //     child: Column(
  //       children: [
  //         Expanded(
  //           child: ListView.builder(
  //             // physics: BouncingScrollPhysics(),
  //             padding: const EdgeInsets.only(top: 10.0),
  //             controller: widget.scrollController,
  //             itemBuilder: (context, index) {
  //               if (index == state.tickets.length) {
  //                 if (state.canLoadmore) {
  //                   return const Padding(
  //                     padding: EdgeInsets.symmetric(vertical: 8.0),
  //                     child: Align(
  //                         alignment: Alignment.center,
  //                         child: CircularProgressIndicator(
  //                           color: kThemeApp,
  //                         )),
  //                   );
  //                 } else {
  //                   return Container(
  //                       padding: const EdgeInsets.all(10.0),
  //                       alignment: Alignment.center,
  //                       child: const Text(
  //                         'No more ticket to load!',
  //                         style:
  //                             TextStyle(fontSize: 14.0, color: Colors.black54),
  //                       ));
  //                 }
  //               }
  //               var item = state.tickets[index];
  //               return ItemTicket(
  //                   isDeleted: item.isDeleted,
  //                   indexx: index,
  //                   ticket: item.title,
  //                   channel: item.channel,
  //                   status: item.status,
  //                   fullnameAssign: item.getTicketsAssign.fullname,
  //                   fullnameContact: item.requesterInfo.fullname,
  //                   type: item.type,
  //                   priority: item.priority,
  //                   title: item.title,
  //                   id: item.id,
  //                   ticketId: item.ticketId,
  //                   content: item.getTicketsComment.content,
  //                   contentSystem: item.getTicketsComment.contentSystem,
  //                   datecreate: item.getTicketsComment.datecreate);
  //             },
  //             shrinkWrap: true,
  //             itemCount: state.tickets.length + 1,
  //           ),
  //         )
  //       ],
  //     ),
  //   );
  // }

  dynamic _valueDepartmentSelected;

  showDialogFilter() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return BlocProvider.value(
            value: _cubit,
            child: Center(
              child: Wrap(
                children: [
                  _dialog(
                    color: Colors.grey[100],
                    height: 0.8,
                    width: 0.85,
                    widget: Align(
                      alignment: Alignment.center,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 15, bottom: 5),
                              child: Text('Filter',
                                  style: TextStyle(
                                      fontSize: textLarge,
                                      fontWeight: FontWeight.w500)),
                            ),
                            _paddingdropdown(
                              widget: StatefulBuilder(
                                builder: (context, setState) =>
                                    DropdownButtonHideUnderline(
                                  child: DropdownButton2(
                                    iconSize: 0,
                                    hint: Text(
                                      'Status',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey,
                                          fontSize: textMini),
                                    ),
                                    dropdownDecoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    isExpanded: true,
                                    onChanged: (newValue) {
                                      setState(() {
                                        statusList.add(newValue.toString());
                                        _valuestatus = newValue.toString();
                                      });
                                    },
                                    value: _valuestatus,
                                    items: listtrangthai
                                        .map<DropdownMenuItem<String>>((value) {
                                      return DropdownMenuItem(
                                          value: value,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4, horizontal: 8),
                                            height: 32,
                                            decoration: const BoxDecoration(
                                                color: Colors.white),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  value,
                                                  style: const TextStyle(
                                                      fontSize: 12),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  width: 15,
                                                  height: 15,
                                                  color: (value == "New")
                                                      ? colorStatus[0]
                                                      : (value == "Open")
                                                          ? colorStatus[1]
                                                          : (value == "Pending")
                                                              ? colorStatus[2]
                                                              : colorStatus[3],
                                                ),
                                              ],
                                            ),
                                          ));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                            _paddingdropdown(
                              widget: StatefulBuilder(
                                builder: (context, setState) =>
                                    DropdownButtonHideUnderline(
                                  child: DropdownButton2(
                                    dropdownMaxHeight: 200,
                                    iconSize: 0,
                                    hint: Text(
                                      'Department',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey,
                                          fontSize: textMini),
                                    ),
                                    dropdownDecoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    isExpanded: true,
                                    onChanged: (newValue) {
                                      setState(() {
                                        _valueDepartmentSelected = newValue;
                                      });
                                    },
                                    value: _valueDepartmentSelected,
                                    items: _cubit.state.departments
                                        .map<DropdownMenuItem<dynamic>>((e) {
                                      return DropdownMenuItem(
                                          value: e,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                e['team_name'],
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const Padding(
                                                  padding: EdgeInsets.only(
                                                      bottom: 4)),
                                              Text(
                                                '${e['countAgent']} member',
                                                style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 10),
                                              )
                                            ],
                                          ));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialogSearchAgent(context,
                                    _keySearchAgentRequester, AGENT_REQUESTER);
                              },
                              child: Container(
                                height: 40,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 20),
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(left: 12),
                                    ),
                                    BlocBuilder<TicketsCubit, TicketsState>(
                                      builder: (context, state) {
                                        if (state.status ==
                                            StateStatus.onChooseAgent) {
                                          return Text(
                                            _nameRequesterSelected ??
                                                "Requester",
                                            style: TextStyle(
                                                color:
                                                    (_nameRequesterSelected !=
                                                            null)
                                                        ? Colors.black
                                                        : Colors.grey,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500),
                                          );
                                        }
                                        return const Text(
                                          'Requester',
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500),
                                        );
                                      },
                                    ),
                                    const Spacer(),
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialogSearchAgent(context,
                                    _keySearchAgentRequester, AGENT_ASSIGNEE);
                              },
                              child: Container(
                                height: 40,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 20),
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(left: 12),
                                    ),
                                    BlocBuilder<TicketsCubit, TicketsState>(
                                      builder: (context, state) {
                                        if (state.status ==
                                            StateStatus.onChooseAgent) {
                                          return Text(
                                            _nameAssigneeSelected ?? "Assignee",
                                            style: TextStyle(
                                                color: (_nameAssigneeSelected !=
                                                        null)
                                                    ? Colors.black
                                                    : Colors.grey,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500),
                                          );
                                        }
                                        return const Text(
                                          'Assignee',
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500),
                                        );
                                      },
                                    ),
                                    const Spacer(),
                                  ],
                                ),
                              ),
                            ),
                            _paddingdropdown(
                              widget: StatefulBuilder(
                                builder: (context, setState) =>
                                    DropdownButtonHideUnderline(
                                  child: DropdownButton2(
                                    iconSize: 0,
                                    hint: Text(
                                      'Priority',
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w500,
                                          fontSize: textMini),
                                    ),
                                    dropdownDecoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    isExpanded: true,
                                    value: _valuepriority,
                                    onChanged: (newValue) {
                                      setState(() {
                                        _valuepriority = newValue.toString();
                                      });
                                    },
                                    items: listdouutien
                                        .map<DropdownMenuItem<String>>((value) {
                                      return DropdownMenuItem(
                                        value: value,
                                        child: Container(
                                            height: 32,
                                            color: Colors.white,
                                            margin: const EdgeInsets.only(
                                                bottom: 4),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4, horizontal: 8),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  value,
                                                  style: const TextStyle(
                                                      fontSize: 12),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  width: 15,
                                                  height: 15,
                                                  color: (value == "Urgent")
                                                      ? colorPriority[0]
                                                      : (value == "High")
                                                          ? colorPriority[1]
                                                          : (value == "Medium")
                                                              ? colorPriority[2]
                                                              : colorPriority[
                                                                  3],
                                                )
                                              ],
                                            )),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Padding(
                                    padding: const EdgeInsets.only(
                                        right: 20, top: 10, bottom: 8),
                                    child: _button(
                                        text: 'Cancel',
                                        onpressed: _cancelfilter(),
                                        colortext: kBlackColor,
                                        colorbutton: k9E9E9E)),
                                ElevatedButton(
                                  onPressed: () {
                                    print(
                                        'department selected: ${_cubit.idSelectedDepartment}');
                                    print(
                                        'id agent selected: ${_cubit.idSelectedAgent}');
                                    _cubit.filter(
                                      valueTime,
                                      _valuepriority,
                                      statusList.toList(),
                                      _valuerequester,
                                      (_cubit.idSelectedAgent != null)
                                          ? _cubit.idSelectedAgent.toString()
                                          : _valueassignee,
                                      (_valueDepartmentSelected != null)
                                          ? _valueDepartmentSelected['team_id']
                                              .toString()
                                          : null,
                                    );
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shape: const StadiumBorder(),
                                    // side: BorderSide(color: Colors.black, width: 0.6),
                                    primary: Colors.green[400],
                                  ),
                                  child: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 5),
                                    child: Text(
                                      "Submit",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ),
                                const Padding(
                                    padding: EdgeInsets.only(right: 12))
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }

  printInf() {
    print('setSsssstate:::');
  }

  List<Color> colorPriority = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];

  List<Color> colorStatus = [
    kNewStatus,
    kOpenStatus,
    kPendingStatus,
    kSolvedStatus
  ];

  final TextEditingController _keySearchAgentRequester =
      TextEditingController();
  final TextEditingController _keySearchAgentAssignee = TextEditingController();

  static const int AGENT_REQUESTER = 1;
  static const int AGENT_ASSIGNEE = 0;

  late SearchAgentCubit searchAgentCubit;

  void showDialogSearchAgent(
      BuildContext contextParams, TextEditingController controller, int type) {
    showDialog(
        barrierColor: Colors.transparent,
        context: contextParams,
        builder: (contextDialog) {
          return _dialog(
              color: Colors.white,
              height: 0.5,
              width: 0.85,
              widget: BlocProvider(
                create: (context) => SearchAgentCubit(InitState()),
                child: Builder(builder: (context) {
                  return SizedBox(
                    height: 360,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: TextField(
                            onSubmitted: (value) {
                              if (controller.text.isEmpty) return;
                              _cubit.fetchAgentByName(controller.text);
                            },
                            controller: controller,
                            decoration: const InputDecoration(
                                labelText: 'Search',
                                suffixIcon: Icon(Icons.search_sharp)),
                          ),
                        ),
                        BlocBuilder<TicketsCubit, TicketsState>(
                            builder: (contextBuilder, state) {
                          if (state.status == StateStatus.searchSuccess) {
                            List<dynamic> agents = state.searchedAgents;
                            if (agents.isEmpty) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Text(
                                    "Empty data",
                                    style: TextStyle(
                                        color: Colors.grey,
                                        fontStyle: FontStyle.italic),
                                  ),
                                ),
                              );
                            }
                            return Expanded(
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: agents.length,
                                  scrollDirection: Axis.vertical,
                                  itemBuilder: (context, index) {
                                    return Column(
                                      children: [
                                        InkWell(
                                          onTap: () async {
                                            if (type == AGENT_ASSIGNEE) {
                                              _idAssigneeSelected =
                                                  (agents[index]['id'])
                                                      .toString();
                                              _nameAssigneeSelected =
                                                  agents[index]['fullname'];
                                            } else {
                                              _idRequesterSelected =
                                                  (agents[index]['id'])
                                                      .toString();
                                              _nameRequesterSelected =
                                                  agents[index]['fullname'];
                                              print(
                                                  'NAME::::::: $_nameRequesterSelected');
                                            }
                                            await _cubit.selectAgent();
                                            controller.text = "";
                                            Navigator.pop(context);
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 8),
                                            padding: const EdgeInsets.all(8),
                                            decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(12))),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                (agents[index]['picture'] !=
                                                            null &&
                                                        agents[index]
                                                                ['picture'] !=
                                                            "")
                                                    ? Container(
                                                        margin: const EdgeInsets
                                                            .only(right: 8),
                                                        height: 30,
                                                        width: 30,
                                                        child: CircleAvatar(
                                                          backgroundImage:
                                                              NetworkImage(
                                                                  "https://dev2022.midesk.vn/upload/images/userthumb/${agents[index]['picture']}"),
                                                        ),
                                                      )
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .only(right: 8),
                                                        height: 30,
                                                        width: 30,
                                                        child: const Icon(
                                                            Icons.person)),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      agents[index]["fullname"],
                                                      style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 12),
                                                    ),
                                                    const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                bottom: 4)),
                                                    Text(
                                                      agents[index]["email"],
                                                      style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 12),
                                                    ),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                        const Divider(
                                          color: Colors.grey,
                                        ),
                                      ],
                                    );
                                  }),
                            );
                          }
                          if (state.status == StateStatus.searchLoading) {
                            return const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            );
                          }
                          return const SizedBox();
                        }),
                      ],
                    ),
                  );
                }),
              ));
        });
  }

  _showdialogpickertime(BuildContext context) {
    DateTime endDateObj = DateTime.now();
    DateTime startDateObj = endDateObj.subtract(const Duration(days: 30));
    ticketbegin =
        '${startDateObj.day}/${startDateObj.month}/${startDateObj.year}';
    ticketend = '${endDateObj.day}/${endDateObj.month}/${endDateObj.year}';
    showDialog(
        context: context,
        builder: ((BuildContext context) {
          return _dialog(
            color: Colors.grey[100],
            height: 0.7,
            width: 0.8,
            widget: Wrap(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        child: Text(
                          'Select Ticket Time Created',
                          style: TextStyle(
                              fontSize: textLarge, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        child: Text(
                          'Begin :',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: textMedium),
                        ),
                      ),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.2,
                        child: CupertinoDatePicker(
                          minimumYear: startDateObj.year,
                          minimumDate: startDateObj,
                          maximumDate: endDateObj,
                          maximumYear: endDateObj.year,
                          dateOrder: DatePickerDateOrder.dmy,
                          initialDateTime: startDateObj,
                          mode: CupertinoDatePickerMode.date,
                          onDateTimeChanged: (DateTime startdate) {
                            setState(() {
                              ticketbegin =
                                  DateFormat('dd/MM/yyyy').format(startdate);
                            });
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 16),
                        child: Text(
                          'End :',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: textMedium),
                        ),
                      ),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.2,
                        child: CupertinoDatePicker(
                            minimumDate: startDateObj,
                            minimumYear: startDateObj.year,
                            maximumYear: endDateObj.year,
                            maximumDate: endDateObj,
                            dateOrder: DatePickerDateOrder.dmy,
                            initialDateTime: endDateObj,
                            mode: CupertinoDatePickerMode.date,
                            onDateTimeChanged: (DateTime enddate) {
                              setState(() {
                                ticketend = DateFormat('dd/MM/yyyy')
                                    .format(enddate)
                                    .toString();
                              });
                            }),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                              padding: const EdgeInsets.only(
                                  right: 20, top: 0, bottom: 10),
                              child: _button(
                                  text: 'Cancel',
                                  onpressed: _canceldatetime(),
                                  colortext: kBlackColor,
                                  colorbutton: k9E9E9E)),
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 0, bottom: 10, right: 20, left: 7),
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  txtdate.text = '$ticketbegin - $ticketend';
                                  Navigator.pop(context);
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  primary: Colors.green[400]),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                child: Text(
                                  'Confirm',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        }));
  }

  _dialog({required color, required height, required width, required widget}) {
    return Dialog(
        backgroundColor: color,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))),
        insetPadding:
            const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
        child: Container(
          // height: MediaQuery.of(context).size.height * height,
          width: MediaQuery.of(context).size.width * width,
          decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(15))),
          child: widget,
        ));
  }

  _canceldatetime() {
    ticketbegin = null;
    ticketend = null;
  }

  _cancelfilter() {
    txtdate.text = '';
    txtfilter.text = '';
    _valuestatus = null;
    _valuerequester = null;
    _valuedepartment = null;
    _valueassignee = null;
    _valuepriority = null;
    _valuecategory = null;
    _valuelastupdate = null;
    _valueoldestupdate = null;
  }

  _button(
      {required text,
      required onpressed,
      required colortext,
      required colorbutton}) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          Navigator.pop(context);
          onpressed;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Text(
          text,
          style: TextStyle(color: colortext, fontWeight: FontWeight.w500),
        ),
      ),
      style: ElevatedButton.styleFrom(
        shape: const StadiumBorder(),
        // side: BorderSide(color: Colors.black, width: 0.6),
        primary: colorbutton,
      ),
    );
  }

  _paddingdropdown({required widget}) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: Container(
            height: 42,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 1, color: Colors.white),
                borderRadius: BorderRadius.circular(5)),
            child: widget));
  }

  _actionAgent({required BuildContext context, required TicketsState state}) {
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                  color: '#F4F4F4'.HextoColor(),
                ),

                //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),

                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          child: const Text(
                            'Agent',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          color: '#F4F4F4'.HextoColor(),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: edittingSearch,
                              decoration: InputDecoration(
                                  hintText: 'Search',
                                  hintStyle:
                                      TextStyle(color: '#CFCFCF'.HextoColor()),
                                  suffixIcon: IconButton(
                                    color: Colors.green,
                                    icon: const Icon(Icons.search),
                                    onPressed: () {},
                                  )),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.42,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) {
                                return Card(
                                  child: ListTile(
                                    onTap: () {
                                      _cubit.changeNameDepart(
                                          data: state.agents[index]
                                                  ['fullname'] ??
                                              "null name");
                                      _cubit.getTicketByAgentCubit(
                                          idAgent:
                                              state.agents[index]['id'] ?? 13,
                                          idDepartment: state.idDepartment);
                                      Navigator.pop(context);
                                    },
                                    title: Text(
                                      state.agents[index]['fullname'] ??
                                          "null name",
                                      style: TextStyle(
                                        color: '#69BC86'.HextoColor(),
                                        fontSize: 16.0,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.primaries[_random
                                              .nextInt(Colors.primaries.length)]
                                          [_random.nextInt(9) * 100],
                                    ),
                                    subtitle: Text(
                                      state.agents[index]['email'] ??
                                          "null email",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                );
                              },
                              itemCount: state.agents.length,
                              shrinkWrap: true,
                            ),
                          ),
                        ),
                      ],
                    )),
              ),
            ),
          );
        });
  }

  // String getValueAssigneeFromAgents(){
  //   _cubit.agents.forEach((element) {
  //     if(element[])
  //   });
  // }

  String? ticketbegin;
  String? ticketend;
  TextEditingController txtdate = TextEditingController();
  TextEditingController txtfilter = TextEditingController();
  TextEditingController txtstt = TextEditingController();
  TextEditingController txtassignee = TextEditingController();
  TextEditingController txtdepartment = TextEditingController();
  TextEditingController txtagent = TextEditingController();
  TextEditingController edittingSearch = TextEditingController();

  final _random = Random();
  List<String> Department = [
    'Chat,CSKH,CSKH 2,Hỗ Trợ Kỹ Thuật,Kế Toán,THN-Team1,Total'
  ];
  List<String> ChatAgent = [
    'ChatAgent1',
    'ChatAgent2',
    'ChatAgent3',
    'ChatAgent4'
  ];
  List<String> CSKHAgent = [
    'CSKHAgent1',
    'CSKHAgent2',
    'CSKHAgent3',
    'CSKHAgent4'
  ];
  List<String> CSKH2Agent = [
    'CSKH2Agent1',
    'CSKH2Agent2',
    'CSKH2Agent3',
    'CSKH2Agent4'
  ];
  List<String> HTKTAgent = [
    'HTKTAgent1',
    'HTKTAgent2',
    'HTKTAgent3',
    'HTKTAgent4'
  ];
  List<String> KeToanAgent = [
    'KeToanAgent1',
    'KeToanAgent2',
    'KeToanAgent3',
    'KeToanAgent4'
  ];
  List<String> THNAgent = ['THNAgent1', 'THNAgent2', 'THNAgent3', 'THNAgent4'];

  late Map<String, List<String>> departmentdata = {
    'Chat': ChatAgent,
    'CSKH': CSKHAgent,
    'CSKH2': CSKH2Agent,
    'Hỗ trợ kỹ thuật': HTKTAgent,
    'Kế Toán': KeToanAgent,
    'THN - Team1': THNAgent,
  };

  String? _valuedepartagent;
  String? _valuedepartselect;
  String? _valuestatus;
  String? _valuerequester;
  String? _idRequesterSelected;
  String? _nameRequesterSelected;
  String? _idAssigneeSelected;
  String? _nameAssigneeSelected;
  String? _valuedepartment;
  String? _valueassignee;
  String? _valuepriority;
  String? _valuecategory;
  String? _valuelastupdate;
  String? _valueoldestupdate;

  String? _selectedvalue;
  List name = ['Kỳ trân', 'Hoàng Thiên', 'Thị minh', 'Tráng sỹ', 'Văn Hưng'];
  final List _email = [
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com',
    'mitek@mail.com'
  ];

  List<String> listtrangthai = ['New', 'Open', 'Pending', 'Solved'];

  List<Map> listnguoiyeucau = [
    {
      'id': '1',
      'name': 'agent1',
      'image': 'assets/images/user.png',
      'email': 'agent1@gmail.com'
    },
    {
      'id': '2',
      'name': 'agent2',
      'image': 'assets/images/user_2.png',
      'email': 'agent2@gmail.com'
    },
    {
      'id': '3',
      'name': 'agent3',
      'image': 'assets/images/user_3.png',
      'email': 'agent3@gmail.com'
    },
    {
      'id': '4',
      'name': 'agent4',
      'image': 'assets/images/user_4.png',
      'email': 'agent4@gmail.com'
    },
    {
      'id': '5',
      'name': 'agent5',
      'image': 'assets/images/user_5.png',
      'email': 'agent5@gmail.com'
    },
  ];
  List<String> listdouutien = ['Urgent', 'High', 'Medium', 'Low'];
  List<String> listchude = [
    'Giao dịch chuyển tiền (CITAD, SWIFT)',
    'Giao dịch thẻ (POS, CDM)',
    'Gian lận/lừa đảo',
    'Quy trình sản phẩm',
    'Quyền lợi của khách hàng thân thiết (Loyalty Benefits)',
    'Feeddback',
    'Thái độ phục vụ',
    'Lỗi layout khi change ticket',
  ];

  List<String> listngaycapnhat = [
    'Hôm nay',
    'Hôm qua',
    '3 ngày trước',
    '7 ngày trước',
    'Tuần này',
    'Tháng trước',
    'Tháng này',
  ];
  List<String> listngaychuacapnhat = [
    'Hôm nay',
    'Hôm qua',
    '3 ngày trước',
    '7 ngày trước',
    'Tuần này',
    'Tháng trước',
    'Tháng này',
  ];
  List<String> listtinhtrangticket = [
    'Không nghe máy',
    'Thuê bao & sai số',
    'Ở xa',
    'Không nhu cầu'
  ];
}
