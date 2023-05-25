import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../action/actionDialogAssignee.dart';
import '../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../components/text_customize.dart';
import '../../../libs/item_loading.dart';
import '../../../main.dart';
import '../../navigation/router.dart';
import 'ticket/component/shimmer.dart';
import 'ticket/screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key, this.scrollController}) : super(key: key);
  ScrollController? scrollController;
  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final authorize = Authorize();
  late TicketsCubit _bloc;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  var authPermission = Authorize();
  @override
  void initState() {
    super.initState();
    var data = User.fromJson(userMap);
    print('data of Shared');
    print(data.toString());
    var id = data.data_user.agent_id;
    authPermission.init(userMap);
    _bloc = BlocProvider.of<TicketsCubit>(context);
    authorize.init(userMap);
    _bloc.initial(id);
    _bloc.initSocket();
    // _bloc.fetchTickets(id: id);
    widget.scrollController?.addListener(_scrollListener);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _bloc.dispose();
    widget.scrollController?.removeListener(_scrollListener);
  }

// ignore: prefer_typing_uninitialized_variables\

  void _scrollListener() {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    print(widget.scrollController?.position.extentAfter);
    if (widget.scrollController?.position.pixels ==
        widget.scrollController?.position.maxScrollExtent) {
      _bloc.loadmoreTicket(id: id);
    }
  }

  @override
  Widget build(BuildContext context) {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    return BlocBuilder<TicketsCubit, TicketsState>(builder: (context, state) {
      return Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: buildAppBar(state),
          backgroundColor: kAppBar,
          // actions: [
          //   IconButton(
          //       padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 8.0),
          //       icon: const Icon(Icons.filter_alt),
          //       onPressed: () {
          //         return showdialog();
          //         // ticketDropdownKey.currentContext.callTap();
          //       })
          // ],
        ),
        floatingActionButton: (authPermission.IsAdd('timeline'))
            ? FloatingActionButton(
                backgroundColor: Colors.green,
                onPressed: () {
                  ArgNewTicket data = ArgNewTicket();
                  Navigator.pushNamed<String>(
                          context, RoutePaths.screen_createTicket,
                          arguments: data)
                      .whenComplete(() => _bloc.loadTicketBack(id: id));
                },
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              )
            : null,
        body: BlocBuilder<TicketsCubit, TicketsState>(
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
                  authorize.IsViewDepartment('type')
                      ? Container(
                          color: kF4F4F4,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    DialogAssignee().actionDialogAssignee(
                                        state: state,
                                        context: context,
                                        editingController: txtagent);
                                    // _actionDepartment(context, state);
                                  },
                                  child: Row(
                                    children: [
                                      const Flexible(
                                          child: Icon(
                                        Icons.people_alt_sharp,
                                        size: 15.0,
                                      )),
                                      Flexible(
                                        flex: 5,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0),
                                          child: Text(
                                            state.department ?? "Department",
                                            style: TextStyle(
                                                fontSize: textMini,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ),
                                        ),
                                      ),
                                      const Flexible(
                                          child: Icon(
                                              size: 15.0,
                                              Icons.arrow_drop_down))
                                    ],
                                  ),
                                ),
                              ),
                              (state.department == null)
                                  ? const Text('')
                                  : Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          Future.delayed(Duration.zero, () {
                                            _bloc.fetchAgentByDepartmentsCubit(
                                                id: state.idDepartment);
                                            _actionAgent(
                                                context: context, state: state);
                                          });
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            const Flexible(
                                                child: Icon(
                                              Icons.person,
                                              size: 15.0,
                                            )),
                                            Flexible(
                                              flex: 5,
                                              child: Padding(
                                                  padding: const EdgeInsets
                                                          .symmetric(
                                                      horizontal: 4.0),
                                                  child: Text(
                                                    state.agent,
                                                    // AppString.textAgent,
                                                    style: TextStyle(
                                                        fontSize: textMini,
                                                        overflow: TextOverflow
                                                            .ellipsis),
                                                  )),
                                            ),
                                            const Flexible(
                                                child: Icon(
                                                    size: 15.0,
                                                    Icons.arrow_drop_down))
                                          ],
                                        ),
                                      ),
                                    )
                            ],
                          ))
                      : const SizedBox(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        BlocProvider.of<TicketsCubit>(context)
                            .fetchTickets(refresh: true, id: id)
                            .whenComplete(() => _bloc.getTotalTicketcubit());
                      },
                      child: BlocBuilder<TicketsCubit, TicketsState>(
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
                                    child: state.tickets.length != 0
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
                                        : EmptyDataWidget(
                                            title: 'Ticket not found!'),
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
                _bloc.fetchTickets(refresh: true),
                _bloc.getTotalTicketcubit()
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

  void showdialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Center(
              child: _dialog(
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
                      padding: const EdgeInsets.only(top: 15, bottom: 5),
                      child: Text('Filter',
                          style: TextStyle(
                              fontSize: textLarge,
                              fontWeight: FontWeight.w500)),
                    ),
                    _paddingdropdown(
                      widget: TextFormField(
                          style: TextStyle(fontSize: textMini),
                          readOnly: true,
                          controller: txtdate,
                          decoration: InputDecoration(
                              suffixIcon: Transform.translate(
                                  offset: const Offset(0, 0),
                                  child: const Icon(Icons.arrow_drop_down)),
                              contentPadding: const EdgeInsets.only(
                                  top: 8, left: 10, right: 10, bottom: 0),
                              border: InputBorder.none,
                              hintText: 'Fillter by created time',
                              hintStyle: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini)),
                          onTap: () async {
                            _showdialogpickertime(context);
                          }),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 5),
                      child: Container(
                        color: Colors.black.withOpacity(0.2),
                        height: 1,
                        width: double.infinity,
                      ),
                    ),
                    _paddingdropdown(
                      widget: TextFormField(
                          maxLines: null,
                          textAlign: TextAlign.start,
                          controller: txtfilter,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            isDense: true,
                            contentPadding: const EdgeInsets.only(
                                left: 15, right: 15, top: 0, bottom: 8),
                            border: InputBorder.none,
                            suffix: GestureDetector(
                              onTap: () {
                                txtfilter.clear();
                              },
                              child: Transform.translate(
                                offset: const Offset(0.0, 10.0),
                                child: const Icon(
                                  Icons.highlight_remove,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                            hintText: 'Subject',
                            hintStyle: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: textMini),
                          ),
                          style: TextStyle(
                              color: Colors.black, fontSize: textMini)),
                    ),
                    _paddingdropdown(
                      widget: StatefulBuilder(
                        builder: (context, setState) =>
                            DropdownButtonHideUnderline(
                          child: DropdownButton2(
                            hint: Text(
                              'Status',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                  fontSize: textMini),
                            ),
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,
                            onChanged: (newValue) {
                              setState(() {
                                _valuestatus = newValue.toString();
                              });
                            },
                            value: _valuestatus,
                            items: listtrangthai
                                .map<DropdownMenuItem<String>>((Newvalue) {
                              return DropdownMenuItem(
                                value: Newvalue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      Newvalue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valuestatus = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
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
                            hint: Text(
                              'Requester',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,
                            value: _valuerequester,
                            onChanged: (newValue) {
                              setState(() {
                                _valuerequester = newValue.toString();
                              });
                            },
                            items: listnguoiyeucau.map((Map map) {
                              return DropdownMenuItem(
                                value: map['id'].toString(),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      InputChip(
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.padded,
                                        backgroundColor: Colors.white,
                                        deleteIconColor: Colors.green,
                                        avatar: Image.asset(
                                          map['image'],
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.06,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.06,
                                        ),
                                        label: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              map['name'],
                                              style:
                                                  TextStyle(fontSize: textMini),
                                            ),
                                            Text(
                                              map['email'],
                                              style: TextStyle(
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  color: Colors.grey,
                                                  fontSize: textMini),
                                            )
                                          ],
                                        ),
                                        onDeleted: () {
                                          setState(
                                            () {
                                              _valuerequester = null;
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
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
                            hint: Text(
                              'Department',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,

                            // hint: Text('Bộ phận xử lý'),
                            value: _valuedepartment,
                            onChanged: (newValue) {
                              setState(() {
                                _valuedepartment = newValue.toString();
                              });
                            },
                            items: listbophanxuly.map((newValue) {
                              return DropdownMenuItem(
                                value: newValue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      newValue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valuedepartment = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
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
                            hint: Text(
                              'Assignee',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,

                            // hint: Text('Người xử lý'),
                            value: _valueassignee,
                            onChanged: (newValue) {
                              setState(() {
                                _valueassignee = newValue.toString();
                              });
                            },
                            items: listnguoiyeucau.map((Map map) {
                              return DropdownMenuItem(
                                value: map['id'].toString(),
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      InputChip(
                                        backgroundColor: Colors.white,
                                        deleteIconColor: Colors.green,
                                        avatar: Image.asset(
                                          map['image'],
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.06,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.06,
                                        ),
                                        label: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              map['name'],
                                              style:
                                                  TextStyle(fontSize: textMini),
                                            ),
                                            Text(
                                              map['email'],
                                              style: TextStyle(
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  color: Colors.grey,
                                                  fontSize: textMini),
                                            )
                                          ],
                                        ),
                                        onDeleted: () {
                                          setState(
                                            () {
                                              _valueassignee = null;
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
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
                            iconSize: 0,
                            hint: Text(
                              'Priority',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,

                            // hint: Text('Độ ưu tiên'),
                            value: _valuepriority,
                            onChanged: (newValue) {
                              setState(() {
                                _valuepriority = newValue.toString();
                              });
                            },
                            items: listdouutien.map((newValue) {
                              return DropdownMenuItem(
                                value: newValue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      newValue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valuepriority = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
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
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            hint: Text(
                              'Category',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            isExpanded: true,
                            value: _valuecategory,
                            onChanged: (newValue) {
                              setState(() {
                                _valuecategory = newValue.toString();
                              });
                            },
                            items: listchude.map((newValue) {
                              return DropdownMenuItem(
                                value: newValue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      newValue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valuecategory = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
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
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,
                            hint: Text(
                              'Last updated ticket',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            value: _valuelastupdate,
                            onChanged: (newValue) {
                              setState(() {
                                _valuelastupdate = newValue.toString();
                              });
                            },
                            items: listngaycapnhat.map((newValue) {
                              return DropdownMenuItem(
                                value: newValue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      newValue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valuelastupdate = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
                              );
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
                            dropdownDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            isExpanded: true,
                            hint: Text(
                              'Oldest updated ticket',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                  fontSize: textMini),
                            ),
                            value: _valueoldestupdate,
                            onChanged: (newValue) {
                              setState(() {
                                _valueoldestupdate = newValue.toString();
                              });
                            },
                            items: listngaychuacapnhat.map((newValue) {
                              return DropdownMenuItem(
                                value: newValue,
                                child: Container(
                                  alignment: Alignment.centerLeft,
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    deleteIconColor: Colors.green,
                                    label: Text(
                                      newValue,
                                      style: TextStyle(fontSize: textMini),
                                    ),
                                    onDeleted: () {
                                      setState(
                                        () {
                                          _valueoldestupdate = null;
                                        },
                                      );
                                    },
                                  ),
                                ),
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
                        Padding(
                            padding: const EdgeInsets.only(
                                top: 10, bottom: 8, right: 20, left: 7),
                            child: _button(
                                text: 'Submit',
                                onpressed: null,
                                colortext: kWhiteColor,
                                colorbutton: Colors.green[400])),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ));
        });
  }

  _showdialogpickertime(BuildContext context) {
    showDialog(
        context: context,
        builder: ((BuildContext context) {
          return _dialog(
            color: Colors.grey[100],
            height: 0.7,
            width: 0.8,
            widget: Align(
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
                          fontWeight: FontWeight.bold, fontSize: textMedium),
                    ),
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.2,
                    child: CupertinoDatePicker(
                      maximumYear: DateTime.now().year,
                      dateOrder: DatePickerDateOrder.dmy,
                      initialDateTime: DateTime.now(),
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
                          fontWeight: FontWeight.bold, fontSize: textMedium),
                    ),
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.2,
                    child: CupertinoDatePicker(
                        maximumYear: DateTime.now().year,
                        dateOrder: DatePickerDateOrder.dmy,
                        initialDateTime: DateTime.now(),
                        mode: CupertinoDatePickerMode.date,
                        onDateTimeChanged: (DateTime enddate) {
                          setState(() {
                            ticketend = DateFormat('dd/MM/yyyy')
                                .format(enddate)
                                .toString();
                          });
                        }),
                  ),
                  Expanded(
                    child: Row(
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
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 5),
                              child: Text(
                                'Confirm',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                                shape: const StadiumBorder(),
                                primary: Colors.green[400]),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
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
          height: MediaQuery.of(context).size.height * height,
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

                            //    padding: const EdgeInsets.all(10.0),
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
                                      _bloc.reloadName(
                                          data2: state.agents[index]
                                                  ['fullname'] ??
                                              "null name");
                                      _bloc.getTicketByAgentCubit(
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
  var dataAssignee = Ticket.fakeDataAssignee;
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

  List<String> listbophanxuly = [
    'Chat',
    'CSKH2',
    'CSKH',
    'Hỗ trợ kỹ thuật',
    'Kế Toán',
    'THN - Team1',
  ];
  List<String> listdouutien = ['Khẩn cấp', 'Cao', 'Trung bình', 'Thấp'];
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
