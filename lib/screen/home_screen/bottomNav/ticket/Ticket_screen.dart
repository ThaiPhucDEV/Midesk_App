import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/show_hidden_bottombar.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../../accessories/size/scale_size.dart';
import '../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../components/text_customize.dart';
import '../../../../libs/auths/authorize.dart';
import '../../../../model/user/user_locator.dart';
import '../../../../service/service_location.dart';
import '../../../../utils/app_env.dart';
import '../../../../utils/funtion_common.dart';
import '../../../navigation/router.dart';
import 'component/shimmer.dart';
import 'screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key, this.scrollController}) : super(key: key);
  ScrollController? scrollController;
  @override
  State<TicketScreen> createState() => TicketScreenState();
}

class TicketScreenState extends State<TicketScreen> {
  final authorize = Authorize();
  late TicketsCubit _cubit;
  // var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  var authPermission = Authorize();
  List<String> listTimePicker = ["Today", "1 week", "1 month"];
  String titleTicketPrefe = '';
  int deleteTicketPrefe = -1;
  String ticketIdPrefe = "-1";
  bool showPin = false;
  String getStringListPicker(String data) {
    switch (data) {
      case "Today":
        return translation(context).today;
      case "1 week":
        return translation(context).oneWeek;
      case "1 month":
        return translation(context).oneMonth;
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    var data = locator.get<UserLocator>().getUser();
    var id = data.data_user.agent_id;
    authPermission.init(locator.get<UserLocator>().getUserMap());
    _cubit = BlocProvider.of<TicketsCubit>(context);
    authorize.init(locator.get<UserLocator>().getUserMap());
    _cubit.initData(id);
    print('data2 ${locator.get<UserLocator>().getUser()}');
    _cubit.hideTime(false);
    _cubit.initSocket();
    _cubit.addTicketMergesClear(isClearMerges: true);
    titleTicketPrefe = PreferenceUtils.getString('titleTicketPin') ?? "";
    ticketIdPrefe = PreferenceUtils.getString('ticketId') ?? "";
    deleteTicketPrefe = PreferenceUtils.getInt('deleteTicket') ?? -1;
    FirebaseMessaging.onMessage.listen(handleFirebase);
    widget.scrollController!.addListener(_scrollListener);
  }

  bool isSelectItem = false;
  Map<int, bool> selectedItem = {};

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies

    showPin = PreferenceUtils.getBool('showPin') ?? false;
    print('okk');

    super.didChangeDependencies();
  }

  void handleFirebase(RemoteMessage event) {
    _cubit.getTotalTicketcubit();
  }

  void _scrollListener() {
    if (mounted) {
      if (widget.scrollController!.position.pixels ==
          widget.scrollController!.position.maxScrollExtent) {
        var data = locator.get<UserLocator>().getUser();
        _cubit.loadmoreTicket(
            assignAgents: idAssigneeSelected,
            time: _valueTime,
            requesterId: idRequesterSelected,
            priority: _valuepriority,
            departmentId: _valueDepartmentSelected,
            status: _valuestatus,
            filter: TicketsCubit.valueFilterSelected);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    showPin = PreferenceUtils.getBool('showPin') ?? false;
    var data = locator.get<UserLocator>().getUser();
    var id = data.data_user.agent_id;
    return BlocBuilder<TicketsCubit, TicketsState>(buildWhen: (prev, curr) {
      return curr.status == StateStatus.success;
    }, builder: (context, state) {
      return Scaffold(
        backgroundColor: kWhiteColor,
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: buildAppBar(state),
          automaticallyImplyLeading: false,
          actions: [
            Visibility(
              visible: _cubit.departments.isNotEmpty,
              child: IconButton(
                  padding: const EdgeInsets.all(8.0),
                  icon: const Icon(Icons.filter_alt),
                  onPressed: () {
                    // _valuestatus = null;
                    // statusList = {};
                    // _nameAssigneeSelected = null;
                    // _nameRequesterSelected = null;
                    // _valuepriority = null;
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
                      .whenComplete(() {
                    // return _cubit.loadTicketBack(id: id);
                    clearFilterTime();
                    _cubit.changeTicketFilter(
                        filters: TicketsCubit.valueFilterSelected,
                        id: id,
                        userMap: locator.get<UserLocator>().getUser(),
                        time: _valueTime,
                        status: _valuestatus,
                        assigneeId: idAssigneeSelected,
                        departmentId: (_valueDepartmentSelected != null)
                            ? _valueDepartmentSelected['team_id'].toString()
                            : null,
                        priority: _valuepriority,
                        requesterId: idRequesterSelected);

                    // return _cubit.loadTicketBack(id: id);
                  });
                },
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              )
            : null,
        body: BlocConsumer<TicketsCubit, TicketsState>(
          listener: (context, state) {
            if (state.status == StateStatus.notifiSocket) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  duration: const Duration(seconds: 2),
                  width: 250.0,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20.0))),
                  backgroundColor: kThemeApp.withOpacity(0.8),
                  content: Align(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const SizedBox(
                        width: 22.0,
                        height: 22.0,
                        child: CircularProgressIndicator(color: Colors.blue)),
                    const SizedBox(width: 8.0),
                    Flexible(
                      child: Text(translation(context).updateTicketFromServer,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: kWhiteColor)),
                    )
                  ])),
                  behavior: SnackBarBehavior.floating));
            }
          },
          buildWhen: (prev, curr) {
            return curr.status == StateStatus.failureToken ||
                curr.status == StateStatus.loading ||
                curr.status == StateStatus.failure ||
                curr.status == StateStatus.success;
          },
          builder: (context, state) {
            print('state of ticket screen ${state.status}');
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
              print('SUCESSSSS');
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
      return ItemDropDown(
        value: state.filter,
        value2: state.dataTotal,
        onChangeCallback: () {
          clearFilterTime();
          resetFilter();
          BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
              filters: TicketsCubit.valueFilterSelected,
              id: locator.get<UserLocator>().getId(),
              userMap: locator.get<UserLocator>().getUser(),
              time: _valueTime,
              refresh: true,
              status: _valuestatus,
              assigneeId: idAssigneeSelected,
              departmentId: (_valueDepartmentSelected != null)
                  ? _valueDepartmentSelected['team_id'].toString()
                  : null,
              priority: _valuepriority,
              requesterId: idRequesterSelected);
        },
      );
    }
    if (state.status == StateStatus.failure) {
      return ItemDropDown(
          value: state.filter,
          value2: state.dataTotal,
          onChangeCallback: () {
            clearFilterTime();
            resetFilter();
            BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
                filters: TicketsCubit.valueFilterSelected,
                id: locator.get<UserLocator>().getId(),
                time: _valueTime,
                userMap: locator.get<UserLocator>().getUser(),
                status: _valuestatus,
                assigneeId: idAssigneeSelected,
                departmentId: (_valueDepartmentSelected != null)
                    ? _valueDepartmentSelected['team_id'].toString()
                    : null,
                priority: _valuepriority,
                requesterId: idRequesterSelected);
          });
    }
  }

  Set<String> statusList = {};
  String? _valueTime;

  void clearFilterTime() {
    _valueTime = null;
  }

  void resetFilter() {
    _valuestatus = null;
    statusList.clear();
    _nameAssigneeSelected = null;
    _nameRequesterSelected = null;
    _valueDepartmentSelected = null;
    idRequesterSelected = null;
    idAssigneeSelected = null;
    _valuepriority = null;
    _cubit.agents = [];
  }

  Widget buildCountAction(String nameCount, String? pathSvg, int count,
      int index, bool isSelected) {
    return GestureDetector(
        onTap: () {
          TicketsFilter filters;
          switch (index) {
            case 1:
              filters = TicketsFilter.unresolvedDepartment;
              break;
            case 2:
              filters = TicketsFilter.ticketSolved;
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
          clearFilterTime();
          resetFilter();
          _cubit.hideTime(false);
          BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
              refresh: true,
              filters: filters,
              time: _valueTime,
              userMap: locator.get<UserLocator>().getUser(),
              status: _valuestatus,
              id: locator.get<UserLocator>().getId(),
              assigneeId: idAssigneeSelected,
              departmentId: (_valueDepartmentSelected != null)
                  ? _valueDepartmentSelected['team_id'].toString()
                  : null,
              priority: _valuepriority,
              requesterId: idRequesterSelected);
        },
        child: Column(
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
                        Text(count.toString(),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold))
                      ])),
              const Padding(padding: EdgeInsets.only(bottom: 4)),
              SizedBox(
                child: Text(nameCount,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: (isSelected) ? Colors.black : kThemeApp,
                        fontWeight:
                            (isSelected) ? FontWeight.bold : FontWeight.normal,
                        fontSize: (isSelected) ? 11 : 9)),
              )
            ]));
  }

  buildBody() {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<TicketsCubit, TicketsState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShowHideBottomBar(
                      scrollController: widget.scrollController!,
                      height: Platform.isIOS
                          ? (SizeExtension.safeBlockVertical! * 14)
                          : state.hideTime == true
                              ? 70
                              : 110,
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                                width: MediaQuery.of(context).size.width,
                                height: 80,
                                padding:
                                    const EdgeInsets.only(left: 8, right: 8),
                                color: kF4F4F4,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    buildCountAction(
                                        translation(context).unSolved,
                                        null,
                                        _cubit.unsolvedCount,
                                        0,
                                        TicketsCubit.valueFilterSelected ==
                                            TicketsFilter.yourUnresolved),
                                    buildCountAction(
                                        translation(context).unSolvedTeam,
                                        'assets/icon/ticket_over_time.svg',
                                        _cubit.unsolvedDepartment,
                                        1,
                                        TicketsCubit.valueFilterSelected ==
                                            TicketsFilter.unresolvedDepartment),
                                    buildCountAction(
                                        translation(context).solved,
                                        'assets/icon/ticket_new.svg',
                                        _cubit.solvedCount,
                                        2,
                                        TicketsCubit.valueFilterSelected ==
                                            TicketsFilter.ticketSolved),
                                    buildCountAction(
                                        translation(context).unassigned,
                                        'assets/icon/ticket_not_assign.svg',
                                        _cubit.notAssignCount,
                                        3,
                                        TicketsCubit.valueFilterSelected ==
                                            TicketsFilter.unassigned),
                                    buildCountAction(
                                        translation(context).pending,
                                        'assets/icon/ticket_pending.svg',
                                        _cubit.pendingCount,
                                        4,
                                        TicketsCubit.valueFilterSelected ==
                                            TicketsFilter.pending),
                                  ],
                                )),
                            // if (authorize.IsViewDepartment('type'))
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                      child: Container(
                                          width: 150,
                                          height: 30,
                                          margin:
                                              const EdgeInsets.only(left: 12),
                                          child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 8.0),
                                                  child: Icon(
                                                      Icons.calendar_month,
                                                      color: Colors.grey,
                                                      size: 20),
                                                ),
                                                DropdownButtonHideUnderline(
                                                  child: DropdownButton2(
                                                    itemPadding:
                                                        EdgeInsets.zero,
                                                    hint: Text(
                                                      translation(context).time,
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey),
                                                    ),
                                                    dropdownDecoration:
                                                        BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    onChanged: (newValue) {
                                                      setState(() {
                                                        _valueTime =
                                                            newValue.toString();
                                                        _cubit.time =
                                                            _valueTime;

                                                        _cubit.fetchTickets(
                                                            refresh: true,
                                                            id: locator
                                                                .get<
                                                                    UserLocator>()
                                                                .getId(),
                                                            assigneeId:
                                                                idAssigneeSelected,
                                                            departmentId: (_valueDepartmentSelected !=
                                                                    null)
                                                                ? _valueDepartmentSelected[
                                                                        'team_id']
                                                                    .toString()
                                                                : null,
                                                            filter: TicketsCubit
                                                                .valueFilterSelected,
                                                            priority:
                                                                _valuepriority,
                                                            requesterId:
                                                                idRequesterSelected,
                                                            status:
                                                                _valuestatus,
                                                            time: _valueTime);
                                                      });
                                                    },
                                                    value: _valueTime,
                                                    items: listTimePicker.map<
                                                        DropdownMenuItem<
                                                            String>>((value) {
                                                      return DropdownMenuItem(
                                                        value: value,
                                                        child: Row(children: [
                                                          const SizedBox(
                                                              width: 8.0),
                                                          Text(
                                                              getStringListPicker(
                                                                  value),
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          12)),
                                                        ]),
                                                      );
                                                    }).toList(),
                                                  ),
                                                ),
                                                const Padding(
                                                    padding: EdgeInsets.only(
                                                        right: 8)),
                                                Visibility(
                                                    visible: _valueTime != null,
                                                    child: GestureDetector(
                                                        onTap: () {
                                                          setState(() {
                                                            _valueTime = null;
                                                            _cubit.changeTicketFilter(
                                                                assigneeId:
                                                                    idAssigneeSelected,
                                                                userMap: locator
                                                                    .get<
                                                                        UserLocator>()
                                                                    .getUser(),
                                                                departmentId:
                                                                    (_valueDepartmentSelected !=
                                                                            null)
                                                                        ? _valueDepartmentSelected['team_id']
                                                                            .toString()
                                                                        : null,
                                                                priority:
                                                                    _valuepriority,
                                                                refresh: true,
                                                                requesterId:
                                                                    idRequesterSelected,
                                                                status:
                                                                    _valuestatus,
                                                                time:
                                                                    _valueTime,
                                                                filters:
                                                                    TicketsCubit
                                                                        .valueFilterSelected,
                                                                id: locator
                                                                    .get<
                                                                        UserLocator>()
                                                                    .getId());
                                                          });
                                                        },
                                                        child: const Icon(
                                                            Icons
                                                                .highlight_remove_outlined,
                                                            color: Colors.grey,
                                                            size: 22.0)))
                                              ]))),
                                  if (state.ticketMerges.isNotEmpty)
                                    // Icon (
                                    InkResponse(
                                        onTap: () {
                                          showDialog(
                                              context: context,
                                              builder: (context) {
                                                return BlocProvider.value(
                                                  value: _cubit,
                                                  child: Dialog(
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12.0)),
                                                      child: BlocBuilder<
                                                          TicketsCubit,
                                                          TicketsState>(
                                                        builder:
                                                            (context, state) {
                                                          return Column(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                const Padding(
                                                                  padding:
                                                                      EdgeInsets
                                                                          .only(
                                                                              top: 20.0),
                                                                  child: Text(
                                                                      'Please select an option',
                                                                      style: TextStyle(
                                                                          fontSize:
                                                                              18.0,
                                                                          fontWeight:
                                                                              FontWeight.bold)),
                                                                ),
                                                                SizedBox(
                                                                    height:
                                                                        10.0),
                                                                TextButton(
                                                                  style: ButtonStyle(
                                                                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                              6.0),
                                                                          side:
                                                                              const BorderSide(color: k9E9E9E)))),
                                                                  child: Text(
                                                                      'Merge'),
                                                                  onPressed:
                                                                      () {
                                                                    _cubit
                                                                        .checkConditionMerge();
                                                                  },
                                                                ),
                                                                TextButton(
                                                                  style: ButtonStyle(
                                                                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                              6.0),
                                                                          side:
                                                                              const BorderSide(color: k9E9E9E)))),
                                                                  child: Text(
                                                                      'Delete'),
                                                                  onPressed:
                                                                      () {},
                                                                ),
                                                                ((state.ticketMerges2 ==
                                                                        false))
                                                                    ? Align(
                                                                        alignment:
                                                                            Alignment.bottomLeft,
                                                                        child: Text(
                                                                            '\t\t\t*Để merge cần phải 2 ticket trở lên',
                                                                            style:
                                                                                TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w500, textColor: kredAccent)),
                                                                      )
                                                                    : SizedBox(),
                                                                Container(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        right:
                                                                            10.0),
                                                                    alignment:
                                                                        Alignment
                                                                            .bottomRight,
                                                                    child:
                                                                        TextButton(
                                                                      child: Text(
                                                                          translation(context)
                                                                              .cancel),
                                                                      onPressed:
                                                                          () {},
                                                                    ))
                                                              ]);
                                                        },
                                                      )),
                                                );
                                              }).whenComplete(() {
                                            _cubit.checkConditionMerge(
                                                close: true);
                                          });
                                        },
                                        child: Padding(
                                          padding: state.showPin == true ||
                                                  showPin == true
                                              ? const EdgeInsets.all(0.0)
                                              : const EdgeInsets.only(
                                                  right: 14.0),
                                          child: Row(children: [
                                            Text(state.ticketMerges.length
                                                .toString()),
                                            const Icon(Icons.more_vert, size: 14
                                                // ),
                                                )
                                          ]),
                                        )),
                                  if (state.showPin == true || showPin == true)

                                    // state.isPinTicket.ticketId == ''
                                    //     ? Text('')
                                    //     :
                                    Flexible(
                                        child: Row(children: [
                                      GestureDetector(
                                          onTap: () {
                                            if (state.isPinTicket.ticketId !=
                                                '') {
                                              Navigator.pushNamed(
                                                  context,
                                                  RoutePaths
                                                      .screen_ticketDetail,
                                                  arguments: ArgDetailTicket(
                                                      // index: widget.indexx,
                                                      id: state.isPinTicket.id,
                                                      isDeleted: state
                                                          .isPinTicket
                                                          .isDeleted));
                                            } else if (state
                                                .isPinTicket.ticketId
                                                .contains('')) {
                                              print('doing PreferenceUtils');
                                              int id = PreferenceUtils.getInt(
                                                      'idTicketPin') ??
                                                  -1;
                                              String payload = id.toString();
                                              String newId =
                                                  payload.replaceAll('#', "");
                                              Navigator.pushNamed(
                                                  context,
                                                  RoutePaths
                                                      .screen_ticketDetail,
                                                  arguments: ArgDetailTicket(
                                                      // index: widget.indexx,
                                                      id: int.parse(newId),
                                                      isDeleted:
                                                          deleteTicketPrefe));
                                            }
                                          },
                                          child: Row(children: [
                                            const RotationTransition(
                                              turns: AlwaysStoppedAnimation(
                                                  45 / 360),
                                              child: Icon(Icons.push_pin,
                                                  color: Colors.red,
                                                  size: 22.0),
                                            ),
                                            const SizedBox(width: 2.0),
                                            Container(
                                                width: 130,
                                                child: state.isPinTicket
                                                            .ticketId ==
                                                        ''
                                                    ? Text("[$ticketIdPrefe] $titleTicketPrefe",
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                            fontSize: textSmall,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))
                                                    : Text(
                                                        '[${state.isPinTicket.ticketId}] ${state.isPinTicket.title}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                            fontSize: textSmall,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)))
                                          ])),
                                      GestureDetector(
                                          onTap: () {
                                            _cubit.resetPin();
                                            setState(() {});
                                            // setState(() {
                                            //   // hidePin = false;
                                            // });
                                          },
                                          child: const Icon(
                                              Icons.highlight_remove_outlined,
                                              color: Colors.grey,
                                              size: 22.0))
                                    ]))
                                  // : Flexible(
                                  //     child: Visibility(
                                  //         visible: state.showPin,
                                  //         child: const Row(children: [
                                  //           Expanded(
                                  //             child: SizedBox(),
                                  //           ),
                                  //           Expanded(child: SizedBox())
                                  //         ])))
                                ])
                          ])),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        clearFilterTime();
                        _cubit
                            .changeTicketFilter(
                                refresh: true,
                                filters: TicketsCubit.valueFilterSelected,
                                userMap: locator.get<UserLocator>().getUser(),
                                id: locator.get<UserLocator>().getId(),
                                time: _valueTime,
                                status: _valuestatus,
                                assigneeId: idAssigneeSelected,
                                departmentId: (_valueDepartmentSelected != null)
                                    ? _valueDepartmentSelected['team_id']
                                        .toString()
                                    : null,
                                priority: _valuepriority,
                                requesterId: idRequesterSelected)
                            // BlocProvider.of<TicketsCubit>(context)
                            //     .fetchTickets(
                            //       refresh: true,
                            //       id: id,
                            //     )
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
                                child: Column(children: [
                                  Expanded(
                                      child: state.tickets.isNotEmpty
                                          ? ListView.builder(
                                              // physics: BouncingScrollPhysics(),
                                              padding: const EdgeInsets.only(
                                                  top: 10.0),
                                              controller:
                                                  widget.scrollController,
                                              itemBuilder: (context, index) {
                                                selectedItem[index] =
                                                    selectedItem[index] ??
                                                        false;
                                                bool? isSelectedData =
                                                    selectedItem[index];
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
                                                            const EdgeInsets
                                                                .all(10.0),
                                                        alignment:
                                                            Alignment.center,
                                                        child: const Text(
                                                          'No more ticket to load!',
                                                          style: TextStyle(
                                                              fontSize: 14.0,
                                                              color: Colors
                                                                  .black54),
                                                        ));
                                                  }
                                                }

                                                var item = state.tickets[index];
                                                return Dismissible(
                                                    direction: DismissDirection
                                                        .endToStart,
                                                    key: UniqueKey(),
                                                    // direction:
                                                    //     DismissDirection.horizontal,
                                                    onDismissed:
                                                        (DismissDirection
                                                            direction) {
                                                      print(
                                                          'Dismissed with direction $direction');
                                                    },
                                                    confirmDismiss:
                                                        (DismissDirection
                                                            direction) async {
                                                      final confirmed =
                                                          await showDialog<
                                                                  bool>(
                                                              context: context,
                                                              builder:
                                                                  (context) {
                                                                return BlocProvider
                                                                    .value(
                                                                        value:
                                                                            _cubit,
                                                                        child: CupertinoAlertDialog(
                                                                            title:
                                                                                Text(translation(context).alertPin(item.ticketId)),
                                                                            content: const Text(' '),
                                                                            actions: [
                                                                              TextButton(
                                                                                  onPressed: () {
                                                                                    _cubit.addItemToPin(item);
                                                                                    // hidePin = true;
                                                                                    // widget.scrollController
                                                                                    //     .jumpTo();
                                                                                    Navigator.pop(context);
                                                                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                                                                        backgroundColor: kThemeApp,
                                                                                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(15.0))),
                                                                                        behavior: SnackBarBehavior.floating,
                                                                                        duration: const Duration(milliseconds: 2800),
                                                                                        content: Row(mainAxisSize: MainAxisSize.min, children: [
                                                                                          Icon(
                                                                                            FontAwesomeIcons.circleExclamation,
                                                                                            color: Colors.red.withOpacity(0.8),
                                                                                          ),
                                                                                          const SizedBox(width: 8.0),
                                                                                          Text(translation(context).alertPined(item.ticketId)),
                                                                                        ])));
                                                                                  },
                                                                                  child: Text(translation(context).submit)),
                                                                              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(translation(context).cancel))
                                                                            ]));
                                                              });
                                                      print(
                                                          'Deletion confirmed: $confirmed');
                                                      return confirmed;
                                                    },
                                                    background: Container(
                                                      decoration:
                                                          const BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    12.0)),
                                                        color: Color.fromARGB(
                                                            255, 145, 145, 145),
                                                      ),
                                                      child: const Align(
                                                        alignment: Alignment
                                                            .centerRight,
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  16.0),
                                                          child:
                                                              RotationTransition(
                                                            turns:
                                                                AlwaysStoppedAnimation(
                                                                    45 / 360),
                                                            child: Icon(
                                                                Icons.push_pin,
                                                                color: Colors
                                                                    .white,
                                                                size: 26.0),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    child: ItemTicket(
                                                      isDeleted: item.isDeleted,
                                                      indexx: index,
                                                      ticket: item.title,
                                                      hasView: item
                                                          .firstNotify.hasView,
                                                      channel: item.channel,
                                                      status: item.status,
                                                      fullnameAssign: item
                                                          .getTicketsAssign
                                                          .fullname,
                                                      fullnameContact: item
                                                          .requesterInfo
                                                          .fullname,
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
                                                      datecreate:
                                                          item.datecreate,
                                                      isSelectedData:
                                                          isSelectedData,
                                                      longPress: () {
                                                        _cubit
                                                            .addTicketMergesClear(
                                                                item: item);
                                                        if (!state.ticketMerges
                                                            .contains(item)) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                  shape: RoundedRectangleBorder(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              (12.0))),
                                                                  margin:
                                                                      const EdgeInsets
                                                                              .all(
                                                                          30),
                                                                  behavior:
                                                                      SnackBarBehavior
                                                                          .floating,
                                                                  backgroundColor:
                                                                      Colors
                                                                          .amberAccent,
                                                                  content: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: [
                                                                        Image
                                                                            .asset(
                                                                          'assets/images/merge.png',
                                                                          width:
                                                                              14.0,
                                                                          height:
                                                                              14.0,
                                                                        ),
                                                                        const Padding(
                                                                            padding:
                                                                                EdgeInsets.only(left: 14.0),
                                                                            child: Text('Hãy chọn ticket!', style: TextStyle(color: Colors.black)))
                                                                      ])));
                                                        }
                                                        setState(() {
                                                          selectedItem[index] =
                                                              !isSelectedData!;
                                                          isSelectItem =
                                                              selectedItem
                                                                  .containsValue(
                                                                      true);
                                                        });
                                                        // _cubit.addMerges(item);
                                                      },
                                                      onTap: () {
                                                        if (isSelectItem) {
                                                          _cubit
                                                              .addTicketMergesClear(
                                                                  item: item);
                                                          setState(() {
                                                            selectedItem[
                                                                    index] =
                                                                !isSelectedData!;
                                                            isSelectItem =
                                                                selectedItem
                                                                    .containsValue(
                                                                        true);
                                                          });
                                                        } else {
                                                          // Open Detail Page
                                                          Navigator.pushNamed(
                                                              context,
                                                              RoutePaths
                                                                  .screen_ticketDetail,
                                                              arguments: ArgDetailTicket(
                                                                  index: index,
                                                                  id: item.id,
                                                                  isDeleted: item
                                                                      .isDeleted));
                                                        }
                                                      },
                                                    ));
                                              },
                                              shrinkWrap: true,
                                              itemCount:
                                                  state.tickets.length + 1,
                                            )
                                          : EmptyData())
                                ]));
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
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(state.message),
      const SizedBox(height: 15.0),
      IconButton(
          icon: const Icon(Icons.replay),
          onPressed: () {
            Future.wait([
              _cubit.fetchTickets(refresh: true),
              _cubit.getTotalTicketcubit()
            ]);
          })
    ]));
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
  String? _valuepriority;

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
                    height: 0.55,
                    width: 0.85,
                    widget: Align(
                      alignment: Alignment.center,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5.0),
                              child: Text(translation(context).filter,
                                  style: TextStyle(
                                      fontSize: textLarge,
                                      fontWeight: FontWeight.w500)),
                            ),
                            _paddingdropdown(
                                widget: StatefulBuilder(
                                    builder: (context, setState) =>
                                        Row(children: [
                                          DropdownButtonHideUnderline(
                                              child: DropdownButton2(
                                                  dropdownMaxHeight: 200,
                                                  iconSize: 0,
                                                  hint: Text(
                                                    translation(context).status,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Colors.grey,
                                                        fontSize: textMini),
                                                  ),
                                                  dropdownDecoration:
                                                      BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  isExpanded: false,
                                                  onChanged: (newValue) {
                                                    setState(() {
                                                      statusList.clear();
                                                      statusList.add(
                                                          newValue.toString());
                                                      _valuestatus =
                                                          newValue.toString();
                                                      _cubit.status =
                                                          _valuestatus;
                                                    });
                                                  },
                                                  value: _valuestatus,
                                                  items: listStatus.map<
                                                      DropdownMenuItem<
                                                          String>>((value) {
                                                    return DropdownMenuItem(
                                                        value: value,
                                                        child: Container(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    top: 4,
                                                                    bottom: 4,
                                                                    left: 8,
                                                                    right: 8),
                                                            height: 32,
                                                            width: 200,
                                                            decoration:
                                                                const BoxDecoration(
                                                                    color: Colors
                                                                        .white),
                                                            child: Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    FunctionCommon
                                                                        .titleStatus(
                                                                            value),
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            12),
                                                                  ),
                                                                  const Spacer(),
                                                                  Container(
                                                                      width: 15,
                                                                      height:
                                                                          15,
                                                                      color: (value ==
                                                                              "New")
                                                                          ? colorStatus[
                                                                              0]
                                                                          : (value == "Open")
                                                                              ? colorStatus[1]
                                                                              : (value == "Pending")
                                                                                  ? colorStatus[2]
                                                                                  : colorStatus[3])
                                                                ])));
                                                  }).toList())),
                                          const Spacer(),
                                          Visibility(
                                              visible: _valuestatus != null,
                                              child: GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      _valuestatus = null;
                                                      statusList.clear();
                                                    });
                                                  },
                                                  child: Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 8),
                                                      child: const Icon(Icons
                                                          .highlight_remove_outlined))))
                                        ]))),
                            _paddingdropdown(
                              widget: StatefulBuilder(
                                builder: (context, setState) => Row(
                                  children: [
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton2(
                                        dropdownMaxHeight: 200,
                                        iconSize: 0,
                                        hint: Text(
                                          translation(context).departmentst,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                              fontSize: textMini),
                                        ),
                                        dropdownDecoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        isExpanded: false,
                                        onChanged: (newValue) async {
                                          _valueDepartmentSelected = newValue;
                                          int teamId = _valueDepartmentSelected[
                                              'team_id'];
                                          print('IDIDID: $teamId');
                                          _cubit.departmentId =
                                              teamId.toString();
                                          await _cubit
                                              .fetchAgentByDepartmentsCubit(
                                                  id: teamId);
                                          setState(() {});
                                        },
                                        value: _valueDepartmentSelected,
                                        items: _cubit.departments
                                            .map<DropdownMenuItem<dynamic>>(
                                                (e) {
                                          return DropdownMenuItem(
                                              value: e,
                                              child: SizedBox(
                                                width: 200,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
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
                                                        padding:
                                                            EdgeInsets.only(
                                                                bottom: 4)),
                                                    Text(
                                                      '${e['countAgent']} member',
                                                      style: const TextStyle(
                                                          color: Colors.grey,
                                                          fontSize: 10),
                                                    )
                                                  ],
                                                ),
                                              ));
                                        }).toList(),
                                      ),
                                    ),
                                    const Spacer(),
                                    Visibility(
                                      visible: _valueDepartmentSelected != null,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _valueDepartmentSelected = null;
                                          });
                                        },
                                        child: Container(
                                          margin:
                                              const EdgeInsets.only(right: 8),
                                          child: const Icon(
                                              Icons.highlight_remove_outlined),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                showDialogSearchAgent(context,
                                    _keySearchAgentRequester, AGENT_REQUESTER);
                              },
                              child: Container(
                                height: 50,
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
                                          return Expanded(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _nameRequesterSelected ??
                                                      translation(context)
                                                          .requester,
                                                  style: TextStyle(
                                                      color:
                                                          (_nameRequesterSelected !=
                                                                  null)
                                                              ? Colors.black
                                                              : Colors.grey,
                                                      fontSize: 12),
                                                ),
                                                const Spacer(),
                                                Visibility(
                                                  visible:
                                                      idRequesterSelected !=
                                                          null,
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      _nameRequesterSelected =
                                                          null;
                                                      idRequesterSelected =
                                                          null;
                                                      _cubit.removeAgent();
                                                    },
                                                    child: const Icon(Icons
                                                        .highlight_remove_outlined),
                                                  ),
                                                )
                                              ],
                                            ),
                                          );
                                        }
                                        return Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                _nameRequesterSelected ??
                                                    translation(context)
                                                        .requester,
                                                style: TextStyle(
                                                    color:
                                                        (_nameRequesterSelected !=
                                                                null)
                                                            ? Colors.black
                                                            : Colors.grey,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: textMini),
                                              ),
                                              const Spacer(),
                                              Visibility(
                                                visible:
                                                    _nameRequesterSelected !=
                                                        null,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    _nameRequesterSelected =
                                                        null;
                                                    idRequesterSelected = null;
                                                    _cubit.removeAgent();
                                                  },
                                                  child: const Icon(Icons
                                                      .highlight_remove_outlined),
                                                ),
                                              )
                                            ],
                                          ),
                                        );
                                      },
                                    ),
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
                                height: 50,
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
                                          return Expanded(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _nameAssigneeSelected ??
                                                      translation(context)
                                                          .assignee,
                                                  style: TextStyle(
                                                    color:
                                                        (_nameAssigneeSelected !=
                                                                null)
                                                            ? Colors.black
                                                            : Colors.grey,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Visibility(
                                                  visible:
                                                      _nameAssigneeSelected !=
                                                          null,
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      idAssigneeSelected = null;
                                                      _nameAssigneeSelected =
                                                          null;
                                                      _cubit.removeAgent();
                                                    },
                                                    child: const Icon(Icons
                                                        .highlight_remove_outlined),
                                                  ),
                                                )
                                              ],
                                            ),
                                          );
                                        }
                                        return Expanded(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                _nameAssigneeSelected ??
                                                    translation(context)
                                                        .assignee,
                                                style: TextStyle(
                                                    color:
                                                        (_nameAssigneeSelected !=
                                                                null)
                                                            ? Colors.black
                                                            : Colors.grey,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: textMini),
                                              ),
                                              const Spacer(),
                                              Visibility(
                                                visible:
                                                    _nameAssigneeSelected !=
                                                        null,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    _nameAssigneeSelected =
                                                        null;
                                                    idAssigneeSelected = null;
                                                    _cubit.removeAgent();
                                                  },
                                                  child: const Icon(Icons
                                                      .highlight_remove_outlined),
                                                ),
                                              )
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _paddingdropdown(
                              widget: StatefulBuilder(
                                builder: (context, setState) => Row(
                                  children: [
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton2(
                                        iconSize: 0,
                                        hint: Text(
                                          translation(context).priority,
                                          style: TextStyle(
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500,
                                              fontSize: textMini),
                                        ),
                                        dropdownDecoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        isExpanded: false,
                                        value: _valuepriority,
                                        onChanged: (newValue) {
                                          setState(() {
                                            _valuepriority =
                                                newValue.toString();
                                            _cubit.priority = _valuepriority;
                                          });
                                        },
                                        items: listdouutien
                                            .map<DropdownMenuItem<String>>(
                                                (value) {
                                          return DropdownMenuItem(
                                            value: value,
                                            child: Container(
                                                height: 32,
                                                width: 200,
                                                color: Colors.white,
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4,
                                                        horizontal: 8),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      FunctionCommon
                                                          .titlePriority(value),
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
                                                              : (value ==
                                                                      "Normal")
                                                                  ? colorPriority[
                                                                      2]
                                                                  : colorPriority[
                                                                      3],
                                                    )
                                                  ],
                                                )),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                    const Spacer(),
                                    Visibility(
                                      visible: _valuepriority != null,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _valuepriority = null;
                                          });
                                        },
                                        child: Container(
                                          margin:
                                              const EdgeInsets.only(right: 8),
                                          child: const Icon(
                                              Icons.highlight_remove_outlined),
                                        ),
                                      ),
                                    )
                                  ],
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
                                        text: translation(context).cancel,
                                        onpressed: () {
                                          _cubit.changeTicketFilter(
                                              refresh: false,
                                              userMap: locator
                                                  .get<UserLocator>()
                                                  .getUser(),
                                              id: locator
                                                  .get<UserLocator>()
                                                  .getId(),
                                              time: _valueTime,
                                              filters:
                                                  TicketsFilter.yourUnresolved);
                                          resetFilter();
                                          _cubit.hideTime(false);
                                          Navigator.pop(context);
                                        },
                                        colortext: kBlackColor,
                                        colorbutton: Colors.grey.shade200)),
                                ElevatedButton(
                                  onPressed: () {
                                    _cubit.filter(
                                      filter: TicketsCubit.valueFilterSelected,
                                      time: _valueTime,
                                      priority: _valuepriority,
                                      status: statusList.toList(),
                                      requesterId: (idRequesterSelected != null)
                                          ? idRequesterSelected
                                          : null,
                                      assignAgents: (idAssigneeSelected != null)
                                          ? idAssigneeSelected.toString()
                                          : _valueassignee,
                                      departmentId: (_valueDepartmentSelected !=
                                              null)
                                          ? _valueDepartmentSelected['team_id']
                                              .toString()
                                          : null,
                                    );
                                    _cubit.hideTime(true);
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    shape: const StadiumBorder(),
                                    // side: BorderSide(color: Colors.black, width: 0.6),
                                    primary: Colors.green[400],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5),
                                    child: Text(
                                      translation(context).submit,
                                      style: const TextStyle(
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

  void showDialogSearchAgent(
      BuildContext contextParams, TextEditingController controller, int type) {
    showDialog(
        barrierColor: Colors.transparent,
        context: contextParams,
        builder: (contextDialog) {
          return _dialog(
              color: Colors.white,
              height: 0.55,
              width: 0.85,
              widget: SizedBox(
                height: 360,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.only(top: 12),
                          child: IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.arrow_back)),
                        ),
                        const Spacer(),
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          child: Text(
                            (type == AGENT_REQUESTER)
                                ? translation(context).requester
                                : translation(context).assignee,
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.only(top: 12),
                          child: IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const SizedBox()),
                        ),
                      ],
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.all(10),
                      child: TextField(
                        onSubmitted: (value) {
                          if (controller.text.isEmpty) {
                            _cubit.fetchAgentByName("");
                            return;
                          }
                          _cubit.fetchAgentByName(controller.text);
                        },
                        controller: controller,
                        onChanged: (value) {
                          _cubit.searchLocalAgent(value);
                        },
                        decoration: InputDecoration(
                            labelText: translation(context).search,
                            suffixIcon: GestureDetector(
                                onTap: () {
                                  if (controller.text.isEmpty) {
                                    _cubit.fetchAgentByName("");
                                    return;
                                  }
                                  _cubit.fetchAgentByName(controller.text);
                                },
                                child: const Icon(Icons.search_sharp))),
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
                                  return Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 22),
                                      child: Column(children: [
                                        InkWell(
                                            onTap: () async {
                                              print("TAPPED CHOOSEN AGENTTTTT");
                                              if (type == AGENT_ASSIGNEE) {
                                                idAssigneeSelected =
                                                    (agents[index]['id'])
                                                        .toString();
                                                _cubit.assigneeId =
                                                    idAssigneeSelected;
                                                print(
                                                    'id assignee: $idAssigneeSelected');
                                                _nameAssigneeSelected =
                                                    agents[index]['fullname'];
                                              } else {
                                                idRequesterSelected =
                                                    (agents[index]['id'])
                                                        .toString();
                                                _cubit.requesterId =
                                                    idRequesterSelected;
                                                print(
                                                    'id requester: $idRequesterSelected');

                                                _nameRequesterSelected =
                                                    agents[index]['fullname'];
                                              }
                                              await _cubit.selectAgent();
                                              controller.text = "";
                                              Navigator.pop(context);
                                            },
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 8),
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                12))),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      (agents[index]['picture'] !=
                                                                  null &&
                                                              agents[index][
                                                                      'picture'] !=
                                                                  "")
                                                          ? Container(
                                                              margin:
                                                                  const EdgeInsets
                                                                          .only(
                                                                      right: 8),
                                                              height: 30,
                                                              width: 30,
                                                              child: const Icon(
                                                                  Icons.person))
                                                          // Padding(
                                                          //     padding:
                                                          //         const EdgeInsets.only(
                                                          //             right: 8),
                                                          //     child: CustomizeAvatar(
                                                          //         image:
                                                          //             "https://portal.midesk.vn/upload/images/userthumb/${agents[index]['picture']}",
                                                          //         heigth: 30.0,
                                                          //         width: 30.0))//
                                                          // ? Container(
                                                          //     margin:
                                                          //         const EdgeInsets.only(
                                                          //             right: 8),
                                                          //     height: 30,
                                                          //     width: 30,
                                                          //     child: CircleAvatar(
                                                          //       backgroundImage:
                                                          //           NetworkImage(
                                                          //               "https://dev2022.midesk.vn/upload/images/userthumb/${agents[index]['picture']}"),
                                                          //     ),
                                                          //   )
                                                          : Container(
                                                              margin:
                                                                  const EdgeInsets
                                                                          .only(
                                                                      right: 8),
                                                              height: 30,
                                                              width: 30,
                                                              child: const Icon(
                                                                  Icons
                                                                      .person)),
                                                      Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              agents[index]
                                                                  ["fullname"],
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .black,
                                                                  fontSize: 12),
                                                            ),
                                                            const Padding(
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        bottom:
                                                                            4)),
                                                            Text(
                                                                agents[index]
                                                                    ["email"],
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .black,
                                                                    fontSize:
                                                                        12))
                                                          ])
                                                    ]))),
                                        const Divider(color: Colors.grey)
                                      ]));
                                }));
                      }
                      if (state.status == StateStatus.searchLoading) {
                        return const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator());
                      }
                      if (_cubit.agents.isNotEmpty) {
                        return Expanded(
                          child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: _cubit.agents.length,
                              scrollDirection: Axis.vertical,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 22),
                                  child: Column(
                                    children: [
                                      InkWell(
                                        onTap: () async {
                                          if (type == AGENT_ASSIGNEE) {
                                            idAssigneeSelected =
                                                (_cubit.agents[index]['id'])
                                                    .toString();
                                            _nameAssigneeSelected = _cubit
                                                .agents[index]['fullname'];
                                          } else {
                                            idRequesterSelected =
                                                (_cubit.agents[index]['id'])
                                                    .toString();
                                            _nameRequesterSelected = _cubit
                                                .agents[index]['fullname'];
                                          }
                                          await _cubit.selectAgent();
                                          controller.text = "";
                                          Navigator.pop(context);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(12))),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              (_cubit.agents[index]
                                                              ['picture'] !=
                                                          null &&
                                                      _cubit.agents[index]
                                                              ['picture'] !=
                                                          "")
                                                  ? Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 8),
                                                      height: 30,
                                                      width: 30,
                                                      child: const Icon(
                                                          Icons.person))
                                                  // Container(
                                                  //     margin:
                                                  //         const EdgeInsets.only(
                                                  //             right: 8),
                                                  //     height: 30,
                                                  //     width: 30,
                                                  //     child: CircleAvatar(
                                                  //       backgroundImage:
                                                  //           NetworkImage(
                                                  //               "https://dev2022.midesk.vn/upload/images/userthumb/${_cubit.agents[index]['picture']}"),
                                                  //     ),
                                                  //   )
                                                  : Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 8),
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
                                                    _cubit.agents[index]
                                                        ["fullname"],
                                                    style: const TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 12),
                                                  ),
                                                  const Padding(
                                                      padding: EdgeInsets.only(
                                                          bottom: 4)),
                                                  Text(
                                                    _cubit.agents[index]
                                                        ["email"],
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
                                  ),
                                );
                              }),
                        );
                      }

                      return const SizedBox();
                    }),
                  ],
                ),
              ));
        });
    if (_valueDepartmentSelected == null) {
      _cubit.fetchAgentByName("");
    }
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

  _cancelDatetime() {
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
        onpressed();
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
            height: 50,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 1, color: Colors.white),
                borderRadius: BorderRadius.circular(5)),
            child: widget));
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
  static String? idRequesterSelected;
  String? _nameRequesterSelected;
  static String? idAssigneeSelected;
  String? _nameAssigneeSelected;
  String? _valuedepartment;
  String? _valueassignee;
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

  List<String> listStatus = ["New", "Open", "Pending", "Solved"];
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
  List<String> listdouutien = ['Urgent', 'High', 'Normal', 'Low'];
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
