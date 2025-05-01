import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_details_ticket.dart';
import 'package:midesk/service/call_service.dart';
import 'package:midesk/utils/my_navigator.dart';
import 'package:midesk/utils/show_hide_info.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'package:upgrader/upgrader.dart';
import '../../../../bloc/home/home_state.dart';
import '../../../../bloc/sip/cubit.dart';
import '../../../../service/libs/auths/authorize.dart';
import '../../../../service/libs/dart_sip/src/mifone_helper.dart';
import '../../../../utils/components/widgets/widget_emptydata.dart';
import '../../../call_out/screen_call_out.dart';
import '../../../chat/call/callscreen.dart';
import '../../home_screen.dart';
import '../contact/Contact_screen.dart';
import '../setting/screen/Setting_screen.dart';
import 'export/export_ticket_screen.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart' as sc;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key, this.scrollController}) : super(key: key);
  ScrollController? scrollController;

  @override
  State<TicketScreen> createState() => TicketScreenState();
}

class TicketScreenState extends State<TicketScreen>
    with TickerProviderStateMixin {
  //declare variable used for the screen
  late TicketsCubit _cubit;
  List<String> listTimePicker = ["Today", "1 week", "1 month"];
  String strTitleTicketPrefe = '';
  int deleteTicketPrefe = -1;
  String strTicketIdPrefe = "-1";
  bool showPin = false;
  bool isAlert = false;
  late TabController tabbarController;
  String? _valueStatus;
  static String? idRequesterSelected;
  String? _nameRequesterSelected;
  static String? idAssigneeSelected;
  String? _nameAssigneeSelected;
  List<String> listStatus = ["New", "Open", "Pending", "Solved"];
  List<String> priorities = ['Urgent', 'High', 'Normal', 'Low'];
  List<String> date = ['Today', '1 week', '1 month', 'Custom'];
  List<String> dateOutCustom = ['Today', '1 week', '1 month'];
  // get current state network
  bool isConnected = MyApp.network == NetworkStatus.connect;
  String? isSelectDate;
  String? selectedDate;
  //
  String? isSelectDateMost;
  String? isSelectNoDateMost;

  bool isSelectItem = false;
  Map<int, bool> selectedItem = {};
  //search range datetime
  DateTimeRange dateTimeRange =
      DateTimeRange(start: DateTime.now(), end: DateTime.now());
  String? timeStart;
  String? timeEnd;
  DateTime? start;
  DateTime? end;

  String getStringListPicker(String data) {
    switch (data) {
      case "Today":
        return translation(context).today;
      case "1 week":
        return translation(context).oneWeek;
      case "1 month":
        return translation(context).oneMonth;
      case "Custom":
        return translation(context).custom;
      default:
        return '';
    }
  }

  String getStringCustom(String data) {
    switch (data) {
      case "Custom":
        return translation(context).custom;
      case "Tuỳ chỉnh":
        return translation(context).custom;
      default:
        return '';
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<TicketsCubit>(context);
    _cubit.isHideTime(false);
    _cubit.initialPinTicket();
    var data = locator.get<UserLocator>().getUser();
    var id = data.data_user.agent_id;
    print("${locator.get<UserLocator>().getUser()}");
    CallingPageState.isOpenTicket = false;
    print("CallingPageState ${CallingPageState.isOpenTicket}");
    //call this function if connected with internet
    if (isConnected) {
      _cubit.initialData(id);
      _cubit.initialTicketLocal();
      _cubit.addItemMergesAndClear(isClearMerges: true);
    }
    strTitleTicketPrefe = PreferenceUtils.getString('titleTicketPin') ?? "";
    strTicketIdPrefe = PreferenceUtils.getString('ticketId') ?? "";
    deleteTicketPrefe = PreferenceUtils.getInt('deleteTicket') ?? -1;
    FirebaseMessaging.onMessage.listen(handleFirebase);
    widget.scrollController!.addListener(_scrollListener);
    tabbarController = TabController(length: 2, vsync: this, initialIndex: 0);
  }

  @override
  void didChangeDependencies() {
    showPin = PreferenceUtils.getBool('showPin') ?? false;
    super.didChangeDependencies();
  }

  void handleFirebase(RemoteMessage event) {
    _cubit.getTotalTicketCubit();
  }

  void _scrollListener() {
    if (mounted) {
      //widget.scrollController?.position.pixels == widget.scrollController?.position.maxScrollExtent
      if (widget.scrollController!.position.pixels ==
          widget.scrollController!.position.maxScrollExtent) {
        String idFilterAdv = controllerIdFilterAdvance.text;
        _cubit.loadMoreTicket(
            timeEnd: timeEnd,
            timeStart: timeStart,
            isSelectDate: isSelectDate,
            ticketId: (idFilterAdv.isEmpty) ? null : idFilterAdv,
            channel: _valueChannel,
            isSelectDateMost: isSelectDateMost,
            isSelectNoDateMost: isSelectNoDateMost,
            assignAgents: idAssigneeSelected,
            time: _valueTime,
            requesterId: idRequesterSelected,
            priority: _valuepriority,
            departmentId: _valueDepartmentSelected,
            status: _valueStatus,
            filter: TicketsCubit.valueFilterSelected);
      }
    }
  }

  void resetTimeSearch() {
    setState(() {
      timeStart = null;
      timeEnd = null;
      selectedDate = null;
      isSelectDate = null;
      isSelectDateMost = null;
      isSelectNoDateMost = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    heightDialog = size.height * 0.6;
    showPin = PreferenceUtils.getBool('showPin') ?? false;
    var data = locator.get<UserLocator>().getUser();
    var id = data.data_user.agent_id;
    return BlocConsumer<TicketsCubit, TicketsState>(
        listener: (context, state) {},
        buildWhen: (prev, curr) {
          return curr.status == StateStatus.success;
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
                elevation: 0,
                centerTitle: true,
                title: buildAppBar(state),
                automaticallyImplyLeading: false,
                actions: [
                  if (MyApp.network == NetworkStatus.connect)
                    Visibility(
                        visible: _cubit.departments.isNotEmpty,
                        child: Stack(children: [
                          IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.filter_alt),
                              onPressed: () => showDialogFilter()),
                          if (_getStateFilterAdvanced())
                            const Positioned(
                                right: 12.0, top: 14.0, child: Badge())
                        ]))
                ]),
            floatingActionButton: (Authorize().IsAdd('timeline'))
                ? BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, state) {
                      //initial for button call
                      var keyButton =
                          PreferenceUtils.getBool('addButtonCall') ?? false;
                      log('keyButton ticket screen:: $keyButton');
                      Future.delayed(
                          const Duration(milliseconds: 80),
                          () => BlocProvider.of<HomeCubit>(context)
                              .updateStateButton(keyButton));
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // if (kDebugMode)
                          if (state.activeCall)
                            if (CallService.getInfoSip()?.extension != null)
                              FloatingActionButton(
                                heroTag: "btn1",
                                backgroundColor: Colors.green,
                                onPressed: () => MyNavigator.pushScreen(
                                    context, ScreenCallOut()),
                                child: const Icon(Icons.call),
                              ),
                          const SizedBox(height: 10),
                          FloatingActionButton(
                              heroTag: "btn2",
                              backgroundColor: Colors.green,
                              onPressed: () {
                                // MyNavigator.pushScreen(
                                //     context,
                                //     CallingPage(
                                //       backScreen: true,
                                //       isCallOut: false,
                                //       displayName: '',
                                //       extension: '',
                                //       currCall: null,
                                //     ));
                                // PreferenceUtils.remove('ticketsOff');
                                Navigator.pushNamed<String>(
                                        context, RoutePaths.screen_createTicket,
                                        arguments: ArgNewTicket())
                                    .whenComplete(() {
                                  if (MyApp.network == NetworkStatus.connect) {
                                    clearFilterTime();
                                    _cubit.changeTicketFilter(
                                        filters:
                                            TicketsCubit.valueFilterSelected,
                                        id: id,
                                        userMap: locator
                                            .get<UserLocator>()
                                            .getUser(),
                                        time: _valueTime,
                                        status: _valueStatus,
                                        assigneeId: idAssigneeSelected,
                                        departmentId:
                                            (_valueDepartmentSelected != null)
                                                ? _valueDepartmentSelected[
                                                        'team_id']
                                                    .toString()
                                                : null,
                                        priority: _valuepriority,
                                        requesterId: idRequesterSelected);
                                  } else {
                                    // PreferenceUtils.remove('ticketsOff') ?? "";
                                    // PreferenceUtils.remove('ticketOff') ?? "";
                                    _cubit.initialPinTicketLocal();
                                  }
                                });
                              },
                              child:
                                  const Icon(Icons.add, color: Colors.white)),
                        ],
                      );
                    },
                  )
                : null,
            body: BlocConsumer<TicketsCubit, TicketsState>(
              bloc: _cubit,
              listener: (context, state) {
                if (state.status == StateStatus.handleByStatusCode &&
                        state.message != '' ||
                    state.status == StateStatus.noInternet &&
                        state.message == 'noInternet') {
                  FunctionCommon().dialogHandleByStatusCode(state.message,
                      state.message, () => Navigator.pop(context));
                }
                if (state.status == StateStatus.notifiSocket) {
                  // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  //     duration: const Duration(seconds: 2),
                  //     width: MediaQuery.of(context).size.width - 140,
                  //     elevation: 0,
                  //     shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20.0))),
                  //     backgroundColor: kThemeApp,
                  //     content: Align(
                  //         child: Row(mainAxisSize: MainAxisSize.min, children: [
                  //       const SizedBox(width: 22.0, height: 22.0, child: CircularProgressIndicator(color: Colors.blue)),
                  //       const SizedBox(width: 8.0),
                  //       Flexible(
                  //         child: Text(translation(context).updateTicketFromServer,
                  //             overflow: TextOverflow.ellipsis, style: const TextStyle(color: kWhiteColor)),
                  //       )
                  //     ])),
                  //     behavior: SnackBarBehavior.floating));
                }
                if (state.status == StateStatus.createTicketOff) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(translation(context).addTicketOff),
                    backgroundColor: kThemeApp,
                  ));
                }
                if (state.status == StateStatus.mergeFailed ||
                    state.message == 'mergeSuccess' &&
                        state.status == StateStatus.mergeSucces) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      padding: const EdgeInsets.all(12.0),
                      backgroundColor: state.message == 'mergeSuccess'
                          ? kThemeApp
                          : kRedColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      content: Text(state.message == 'mergeSuccess'
                          ? translation(context).mergeSuccess
                          : FunctionCommon.getAlert(state.message))));
                }
                if (state.status == StateStatus.deleteSucces) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      padding: const EdgeInsets.all(12.0),
                      backgroundColor: kThemeApp,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      content: Text(translation(context).deletedSuccess)));
                }
                // if (state.status == StateStatus.mergeFailed) {
                //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(FunctionCommon.getAlert(state.m))));
                // }
              },
              buildWhen: (prev, curr) {
                return curr.status == StateStatus.failureToken ||
                    curr.status == StateStatus.loading ||
                    curr.status == StateStatus.failure ||
                    curr.status == StateStatus.success;
              },
              builder: (context, state) {
                print('state of ticket screen --------');
                if (state.status == StateStatus.failureToken) {
                  return handleRefreshToken(state);
                }
                if (state.status == StateStatus.loading) {
                  return LoadingShimmer.loadingShimmer(
                      type: TypeLoading.ticket);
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
        valueTotal: state.dataTotal,
        onChangeCallback: () {
          BlocProvider.of<ShowHideBottomCubit>(context).emitHide(true);
          clearFilterTime();
          resetFilter();
          setState(() {
            selectedItem = {};
            isSelectItem = false;
          });
          _cubit.addItemMergesAndClear(isClearMerges: true);
          BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
              filters: TicketsCubit.valueFilterSelected,
              id: locator.get<UserLocator>().getId(),
              userMap: locator.get<UserLocator>().getUser(),
              time: _valueTime,
              status: _valueStatus,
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
          valueTotal: state.dataTotal,
          onChangeCallback: () {
            clearFilterTime();
            resetFilter();
            BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
                filters: TicketsCubit.valueFilterSelected,
                id: locator.get<UserLocator>().getId(),
                time: _valueTime,
                userMap: locator.get<UserLocator>().getUser(),
                status: _valueStatus,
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
    _valueStatus = null;
    statusList.clear();
    _nameAssigneeSelected = null;
    _nameRequesterSelected = null;
    _valueDepartmentSelected = null;
    idRequesterSelected = null;
    idAssigneeSelected = null;
    _valuepriority = null;
    _cubit.agents = [];
    _valueChannel = null;
    controllerIdFilterAdvance.text = '';
    _keySearchAgentAssignee.text = '';
    _keySearchAgentRequester.text = '';
  }

  Widget buildCountAction(String nameCount, String? pathSvg, int count,
      int index, bool isSelected) {
    Size size = MediaQuery.of(context).size;
    return GestureDetector(
        onTap: () {
          //reset mode Merge Ticket & Delete Ticket
          isSelectItem = false;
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
          resetTimeSearch();
          _cubit.isHideTime(false);
          _cubit.changeTicketFilter(
              refresh: false,
              filters: filters,
              time: _valueTime,
              userMap: locator.get<UserLocator>().getUser(),
              status: _valueStatus,
              id: locator.get<UserLocator>().getId(),
              assigneeId: idAssigneeSelected,
              departmentId: (_valueDepartmentSelected != null)
                  ? _valueDepartmentSelected['team_id'].toString()
                  : null,
              priority: _valuepriority,
              requesterId: idRequesterSelected);
          _cubit.addItemMergesAndClear(isClearMerges: true);
          for (var item = 0; item < TicketsFilter.values.length; item++) {
            if (TicketsFilter.values[item] ==
                TicketsCubit.valueFilterSelected) {
              TicketsCubit.currentTotal =
                  "${TicketsCubit.totalAll[item].values}";
            }
          }
          setState(() {
            selectedItem = {};
            isSelectItem = false;
          });
        },
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  width: size.width * 0.17,
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                      color: _cubit.isFilterAdvance
                          ? kWhiteColor
                          : isSelected
                              ? '#5BA46C'.HexToColor()
                              : kWhiteColor,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(10))),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        (pathSvg != null)
                            ? SvgPicture.asset(
                                pathSvg,
                                width: 18,
                                height: 18,
                                color: _cubit.isFilterAdvance
                                    ? null
                                    : isSelected
                                        ? kWhiteColor
                                        : null,
                              )
                            : const SizedBox(),
                        const Padding(padding: EdgeInsets.only(right: 4)),
                        Flexible(
                          child: Text(count.toString(),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.start,
                              maxLines: 2,
                              style: TextStyle(
                                  color: _cubit.isFilterAdvance
                                      ? kBlackColor
                                      : isSelected
                                          ? kWhiteColor
                                          : Colors.black,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        )
                      ])),
              const Padding(padding: EdgeInsets.only(bottom: 4)),
              SizedBox(
                child: Text(nameCount,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        decoration: _cubit.isFilterAdvance
                            ? TextDecoration.none
                            : (isSelected)
                                ? TextDecoration.underline
                                : TextDecoration.none,
                        color: Colors.black54,
                        fontSize: 9.0)),
              )
            ]));
  }

  buildBody() {
    return BlocBuilder<TicketsCubit, TicketsState>(builder: (context, state) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ShowHideBottomBar(
            scrollController: widget.scrollController!,
            height: state.hideTime == true && state.tickets.isNotEmpty
                ? 70.0
                : hiddenCalculator(state)
                    ? 110.0
                    : 80.0,
            // state.showPin || showPin
            //         ? 110.0
            //         : 110.0, //hide and show timepicker when filter advanced
            // height: 110,
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: MediaQuery.of(context).size.width,
                      height: 80,
                      padding: const EdgeInsets.only(left: 8, right: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [kThemeApp.withOpacity(0.45), kThemeApp]),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                  // Container(color: kWhiteColor, height: 3.0),

                  Container(
                      color: kWhiteColor,
                      child: Material(
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                            Flexible(
                                child: Container(
                                    width: 160.0,
                                    height: 30.0,
                                    margin: const EdgeInsets.only(left: 12),
                                    child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          if (!_cubit.isFilterAdvance)
                                            Row(
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8.0),
                                                  child: Icon(
                                                      Icons.calendar_month,
                                                      color: Colors
                                                          .blueGrey.shade400,
                                                      size: 20),
                                                ),
                                                DropdownButtonHideUnderline(
                                                    child: DropdownButton2(
                                                        // itemPadding: EdgeInsets.zero,
                                                        hint: Text(
                                                          translation(context)
                                                              .time,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 12,
                                                                  color: Colors
                                                                      .grey),
                                                        ),
                                                        // dropdownDecoration: BoxDecoration(
                                                        //   borderRadius: BorderRadius.circular(5),
                                                        // ),
                                                        onChanged: (newValue) {
                                                          if (MyApp.network ==
                                                              NetworkStatus
                                                                  .connect) {
                                                            setState(() {
                                                              _valueTime =
                                                                  newValue
                                                                      .toString();
                                                              _cubit.time =
                                                                  _valueTime;
                                                              isSelectItem =
                                                                  false;
                                                              selectedItem = {};
                                                              _cubit.fetchTickets(
                                                                  refresh: true,
                                                                  id: locator
                                                                      .get<
                                                                          UserLocator>()
                                                                      .getId(),
                                                                  assigneeId:
                                                                      idAssigneeSelected,
                                                                  departmentId:
                                                                      (_valueDepartmentSelected !=
                                                                              null)
                                                                          ? _valueDepartmentSelected['team_id']
                                                                              .toString()
                                                                          : null,
                                                                  filter:
                                                                      TicketsCubit
                                                                          .valueFilterSelected,
                                                                  priority:
                                                                      _valuepriority,
                                                                  requesterId:
                                                                      idRequesterSelected,
                                                                  status:
                                                                      _valueStatus,
                                                                  time:
                                                                      _valueTime);
                                                            });
                                                            _cubit.addItemMergesAndClear(
                                                                isClearMerges:
                                                                    true);
                                                          }
                                                        },
                                                        value: _valueTime,
                                                        items: listTimePicker.map<
                                                                DropdownMenuItem<
                                                                    String>>(
                                                            (value) {
                                                          return DropdownMenuItem(
                                                              value: value,
                                                              child: Row(
                                                                  children: [
                                                                    const SizedBox(
                                                                        width:
                                                                            8.0),
                                                                    Text(
                                                                        getStringListPicker(
                                                                            value),
                                                                        style: const TextStyle(
                                                                            fontSize:
                                                                                12)),
                                                                  ]));
                                                        }).toList())),
                                              ],
                                            ),
                                          const Padding(
                                              padding:
                                                  EdgeInsets.only(right: 8)),
                                          Visibility(
                                              visible: _valueTime != null,
                                              child: GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      _valueTime = null;
                                                      selectedItem = {};
                                                      isSelectItem = false;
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
                                                                  ? _valueDepartmentSelected[
                                                                          'team_id']
                                                                      .toString()
                                                                  : null,
                                                          priority:
                                                              _valuepriority,
                                                          refresh: true,
                                                          requesterId:
                                                              idRequesterSelected,
                                                          status: _valueStatus,
                                                          time: _valueTime,
                                                          filters: TicketsCubit
                                                              .valueFilterSelected,
                                                          id: locator
                                                              .get<
                                                                  UserLocator>()
                                                              .getId());
                                                    });
                                                    _cubit
                                                        .addItemMergesAndClear(
                                                            isClearMerges:
                                                                true);
                                                  },
                                                  child: const Icon(
                                                      Icons
                                                          .highlight_remove_outlined,
                                                      color: Colors.grey,
                                                      size: 22.0)))
                                        ]))),
                            if (state.showPin == true || showPin == true)
                              Flexible(
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                    Material(
                                        child: InkWell(
                                            onTap: () {
                                              //get data from local database
                                              // String data = PreferenceUtils.getString('PinTickets') ?? "";
                                              _cubit.initialTicketLocal();
                                              // print("data of list pin : $data");
                                              // print("data of list pinType : ${data.runtimeType}");
                                              //
                                              // List<Tickets> jsonData = TicketsCubit.parseJsonTicketList(data);

                                              buildPinTicketDialog(context);

                                              // if (state.isPinTicket.ticketId != '') {
                                              //   Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                              //       arguments:
                                              //           ArgDetailTicket(id: state.isPinTicket.id, isDeleted: state.isPinTicket.isDeleted));
                                              // } else {
                                              //   // } else if (state.isPinTicket.ticketId.contains('')) {
                                              //   int id = PreferenceUtils.getInt('idTicketPin') ?? -1;
                                              //   String payload = id.toString();
                                              //   String newId = payload.replaceAll('#', "");
                                              //   Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                              //       arguments: ArgDetailTicket(id: int.parse(newId), isDeleted: deleteTicketPrefe));
                                              // }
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
                                              SizedBox(
                                                  child: Text(
                                                      "${translation(context).ticketPined} (${state.ticketPins.length})",
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold))
                                                  // state.isPinTicket.ticketId == ''
                                                  //     ? Text("[$strTicketIdPrefe] $strTitleTicketPrefe",
                                                  //         maxLines: 1,
                                                  //         overflow: TextOverflow.ellipsis,
                                                  //         style: TextStyle(fontSize: textSmall, fontWeight: FontWeight.bold))
                                                  //     : Text('[${state.isPinTicket.ticketId}] ${state.isPinTicket.title}',
                                                  //         maxLines: 1,
                                                  //         overflow: TextOverflow.ellipsis,
                                                  //         style: TextStyle(fontSize: textSmall, fontWeight: FontWeight.bold))
                                                  )
                                            ]))),
                                    // ConstrainedBox(
                                    //   constraints: const BoxConstraints.expand(width: 20, height: 20),
                                    //   child: IconButton(
                                    //       splashColor: Colors.transparent,
                                    //       highlightColor: Colors.transparent,
                                    //       padding: EdgeInsets.zero,
                                    //       onPressed: () {
                                    //         _cubit.resetPin();
                                    //         setState(() {});
                                    //       },
                                    //       icon: const Icon(Icons.highlight_remove_outlined, color: Colors.grey, size: 22.0)),
                                    // ),
                                    if (state.ticketMerges.isNotEmpty)
                                      const SizedBox(width: 10)
                                  ])),
                            if (state.ticketMerges.isNotEmpty &&
                                TicketsCubit.valueFilterSelected !=
                                    TicketsFilter.deleted)
                              InkResponse(
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () {
                                    showDialog(
                                        context: context,
                                        builder: (context) {
                                          return BlocProvider.value(
                                            value: _cubit,
                                            child: buildDialogMergeDelete(),
                                          );
                                        });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 14.0),
                                    child: Row(children: [
                                      SvgPicture.asset(
                                          'assets/icon/ticket_new.svg',
                                          width: 16.0,
                                          height: 16.0),
                                      const SizedBox(width: 4.0),
                                      Text(state.ticketMerges.length.toString(),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      const Icon(Icons.more_vert, size: 14.0)
                                    ]),
                                  )),
                          ])))
                ])),
        Expanded(
            child: RefreshIndicator(
                onRefresh: (MyApp.network == NetworkStatus.connect)
                    ? () async {
                        //call this function to close the advanced filter
                        _cubit.isHideTime(false);
                        resetFilter();
                        resetTimeSearch();
                        //
                        clearFilterTime();
                        selectedItem = {};
                        isSelectItem = false;
                        _cubit.addItemMergesAndClear(isClearMerges: true);
                        _cubit
                            .changeTicketFilter(
                                refresh: true,
                                filters: TicketsCubit.valueFilterSelected,
                                userMap: locator.get<UserLocator>().getUser(),
                                id: locator.get<UserLocator>().getId(),
                                time: _valueTime,
                                isFilterAdvance: _cubit.isFilterAdvance,
                                dataChannel: _valueChannel,
                                idTicket: controllerIdFilterAdvance.text.isEmpty
                                    ? null
                                    : controllerIdFilterAdvance.text,
                                status: _valueStatus,
                                assigneeId: idAssigneeSelected,
                                departmentId: (_valueDepartmentSelected != null)
                                    ? _valueDepartmentSelected['team_id']
                                        .toString()
                                    : null,
                                priority: _valuepriority,
                                requesterId: idRequesterSelected)
                            .whenComplete(() => _cubit.getTotalTicketCubit());
                      }
                    : () async {},
                child: BlocBuilder<TicketsCubit, TicketsState>(
                    buildWhen: (prev, curr) {
                  return curr.status == StateStatus.failure ||
                      curr.status == StateStatus.failureToken ||
                      curr.status == StateStatus.loading ||
                      curr.status == StateStatus.success;
                }, builder: (context, state) {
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
                  }
                  if (state.status == StateStatus.success) {
                    return state.tickets.isNotEmpty
                        ? ListView.builder(
                            physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics()),
                            controller: widget.scrollController,
                            itemBuilder: (context, index) {
                              selectedItem[index] =
                                  selectedItem[index] ?? false;
                              bool? isSelectedData = selectedItem[index];
                              if (index == state.tickets.length) {
                                if (state.canLoadmore) {
                                  return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 8.0),
                                      child: Align(
                                          alignment: Alignment.center,
                                          child: CircularProgressIndicator(
                                              color: kThemeApp)));
                                } else {
                                  return Container(
                                      color: kWhiteColor,
                                      padding: const EdgeInsets.all(10.0),
                                      alignment: Alignment.center,
                                      child: const Text('',
                                          //  translation(context).noTicketToLoad,
                                          style: TextStyle(
                                              fontSize: 14.0,
                                              color: Colors.black54)));
                                }
                              }
                              var item = state.tickets[index];
                              return Slidable(
                                  endActionPane: ActionPane(
                                    extentRatio: 0.4,
                                    motion: const DrawerMotion(),
                                    children: [
                                      SlidableAction(
                                        // An action can be bigger than the others.
                                        onPressed: (context) async {
                                          await showDialog<bool>(
                                              context: context,
                                              builder: (context) {
                                                return BlocProvider.value(
                                                    value: _cubit,
                                                    child: Center(
                                                      child: Dialog(
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15)),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .end,
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          20,
                                                                      horizontal:
                                                                          16.0),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      const RotationTransition(
                                                                        turns: AlwaysStoppedAnimation(45 /
                                                                            360),
                                                                        child: Icon(
                                                                            Icons
                                                                                .push_pin,
                                                                            color:
                                                                                Colors.red,
                                                                            size: 22.0),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              4),
                                                                      Text(
                                                                        translation(context)
                                                                            .warningPinTicket,
                                                                        style: TextStyleCustom.dynamicBoldTextStyle(
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            fontSize: 16),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                  const SizedBox(
                                                                      height:
                                                                          12.0),
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            10.0),
                                                                    child: Text(
                                                                      translation(
                                                                              context)
                                                                          .alertPin(
                                                                              item.ticketId),
                                                                      style: TextStyleCustom.dynamicBoldTextStyle(
                                                                          fontWeight: FontWeight
                                                                              .w400,
                                                                          fontSize:
                                                                              15),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                TextButton(
                                                                    onPressed:
                                                                        () {
                                                                      String
                                                                          data =
                                                                          PreferenceUtils.getString('PinTickets') ??
                                                                              "";
                                                                      List<Tickets>
                                                                          jsonData =
                                                                          TicketsCubit.parseJsonTicketList(
                                                                              data);
                                                                      if (jsonData.any((element) =>
                                                                          element
                                                                              .ticketId ==
                                                                          item.ticketId)) {
                                                                        Navigator.pop(
                                                                            context);
                                                                        MySnackBar.showSnackBar(
                                                                            context,
                                                                            title: translation(context)
                                                                                .alertTicketPined,
                                                                            color:
                                                                                kredAccent,
                                                                            colorIconClose:
                                                                                Colors.white);
                                                                      } else {
                                                                        setState(
                                                                            () {
                                                                          selectedItem =
                                                                              {};
                                                                          isSelectItem =
                                                                              false;
                                                                          _cubit.addItemMergesAndClear(
                                                                              isClearMerges: true);
                                                                        });
                                                                        _cubit.addItemToPin(
                                                                            item);
                                                                        Navigator.pop(
                                                                            context);
                                                                        MySnackBar.showSnackBar(
                                                                            context,
                                                                            title:
                                                                                translation(context).alertPined(item.ticketId),
                                                                            color: kThemeApp);
                                                                      }
                                                                    },
                                                                    child: const Text(
                                                                        'OK')),
                                                                TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                            context,
                                                                            false),
                                                                    child: Text(translation(
                                                                            context)
                                                                        .cancel
                                                                        .toUpperCase())),
                                                                const SizedBox(
                                                                    width:
                                                                        10.0),
                                                              ],
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                    ));
                                              });
                                        },
                                        backgroundColor: Colors.lightGreen,
                                        foregroundColor: Colors.white,
                                        borderRadius: const BorderRadius.only(
                                            bottomLeft: Radius.circular(12.0),
                                            topLeft: Radius.circular(12.0)),
                                        icon: Icons.push_pin,
                                        label: translation(context)
                                            .warningPinTicket,
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                      color: kF4F4F4,
                                      padding: const EdgeInsets.only(top: 0),
                                      child: ItemTicket(
                                          ticket: item,
                                          isSelectedData:
                                              isSelectedData ?? false,
                                          longPress: () {
                                            _cubit.isHideTime(false);
                                            if (MyApp.network ==
                                                    NetworkStatus.connect &&
                                                TicketsCubit
                                                        .valueFilterSelected !=
                                                    TicketsFilter.deleted) {
                                              if (isSelectItem == false) {
                                                setState(() => isAlert = false);
                                              }
                                              _cubit.addItemMergesAndClear(
                                                  item: item);
                                              if (!state.ticketMerges
                                                  .contains(item)) {
                                                _cubit.onActionMerge();
                                                if (!isAlert) {
                                                  snackBarMerge(context);
                                                }
                                                setState(() => isAlert = true);
                                              }
                                              setState(() {
                                                selectedItem[index] =
                                                    !isSelectedData!;
                                                isSelectItem = selectedItem
                                                    .containsValue(true);
                                              });
                                            }
                                          },
                                          onTap: () {
                                            if (isSelectItem) {
                                              _cubit.addItemMergesAndClear(
                                                  item: item);
                                              setState(() {
                                                selectedItem[index] =
                                                    !isSelectedData!;
                                                isSelectItem = selectedItem
                                                    .containsValue(true);
                                              });
                                              _cubit.onActionMerge();
                                            } else {
                                              setState(() => isAlert = false);
                                              Navigator.pushNamed(
                                                      context,
                                                      RoutePaths
                                                          .screen_ticketDetail,
                                                      arguments:
                                                          ArgDetailTicket(
                                                              id: item.id))
                                                  .whenComplete(() {
                                                if (MyApp.network ==
                                                        NetworkStatus.connect &&
                                                    !_cubit.isFilterAdvance) {
                                                  // BlocProvider.of<TicketsCubit>(context).changeTicketFilter(
                                                  //     refresh: false,
                                                  //     filters: TicketsCubit.valueFilterSelected,
                                                  //     id: locator.get<UserLocator>().getId(),
                                                  //     userMap: locator.get<UserLocator>().getUser(),
                                                  //     time: _valueTime,
                                                  //     status: _valueStatus,
                                                  //     assigneeId: idAssigneeSelected,
                                                  //     departmentId:
                                                  //         (_valueDepartmentSelected != null) ? _valueDepartmentSelected['team_id'].toString() : null,
                                                  //     priority: _valuepriority,
                                                  //     requesterId: idRequesterSelected);
                                                  // BlocProvider.of<TicketsCubit>(context).getTotalTicketCubit();
                                                }
                                              });
                                            }
                                          })));
                            },
                            itemCount: state.tickets.length + 1)
                        : ListView(
                            padding: EdgeInsets.only(
                                top: MediaQuery.of(context).size.height * 0.25),
                            children: [EmptyData()]);
                  }
                  return Center(child: EmptyData());
                })))
      ]);
    });
  }

  bool hiddenCalculator(TicketsState state) =>
      state.ticketMerges.isNotEmpty ||
      state.ticketPins.isNotEmpty ||
      !_cubit.isFilterAdvance;

  void snackBarMerge(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular((12.0))),
        margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.amberAccent,
        content: Row(mainAxisSize: MainAxisSize.min, children: [
          Image.asset('assets/images/merge.png', width: 20.0, height: 20.0),
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.only(left: 14.0),
                  child: Text(translation(context).chooseTicket,
                      style: const TextStyle(color: Colors.black))))
        ])));
  }

  Future<dynamic> buildPinTicketDialog(BuildContext context) {
    return showDialog(
        context: context,
        builder: (context) => Center(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Card(
                  // backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0)),
                  child: BlocProvider.value(
                    value: _cubit,
                    child: SizedBox(
                        height: sc.SizeScreen.maxHeight * 0.65,
                        child: Stack(children: [
                          BlocConsumer<TicketsCubit, TicketsState>(
                              builder: (context, state) {
                            return Container(
                                // decoration: BoxDecoration(
                                //     color: Colors.white,
                                //     shape: BoxShape.rectangle,
                                //     borderRadius: BorderRadius.circular(16.0),
                                //     boxShadow: const <BoxShadow>[
                                //       BoxShadow(
                                //         color: Colors.black26,
                                //       ),
                                //     ]),
                                // padding: const EdgeInsets.only(top: 20),
                                // margin: const EdgeInsets.only(top: 15.0, right: 8.0),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                  const SizedBox(height: 5),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      child: Text(
                                          translation(context)
                                              .listTicketPined, //(${state.ticketPins.length})
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500))),
                                  Container(
                                    color: Colors.black26,
                                    height: 0.5,
                                    margin: const EdgeInsets.only(bottom: 6.0),
                                  ),
                                  Expanded(
                                    child: ClipRRect(
                                      child:
                                          ListView(shrinkWrap: true, children: [
                                        if (state.ticketPins.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 100.0),
                                            child: EmptyData(),
                                          ),
                                        for (var item in state.ticketPins)
                                          Slidable(
                                            endActionPane: ActionPane(
                                              extentRatio: 0.4,
                                              motion: const DrawerMotion(),
                                              children: [
                                                SlidableAction(
                                                  onPressed: (context) async {
                                                    showDialog(
                                                        context: context,
                                                        builder: (context) =>
                                                            Center(
                                                                child: Dialog(
                                                                    shape: RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                                20)),
                                                                    child: Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        children: [
                                                                          Padding(
                                                                            padding:
                                                                                const EdgeInsets.only(top: 20),
                                                                            child:
                                                                                Row(
                                                                              children: [
                                                                                const SizedBox(width: 20),
                                                                                SvgPicture.asset('assets/icon/pin_off.svg', color: Colors.red),
                                                                                const SizedBox(width: 5),
                                                                                Text(translation(context).unpinTicket, style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold))
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          Padding(
                                                                              padding: const EdgeInsets.fromLTRB(0.0, 15, 0.0, 20),
                                                                              child: RichText(
                                                                                  text: TextSpan(text: translation(context).alertUnpin, style: DefaultTextStyle.of(context).style, children: <TextSpan>[
                                                                                TextSpan(text: ' ${translation(context).ticket.toLowerCase()}'),
                                                                                TextSpan(text: ' ${item.ticketId}?', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16))
                                                                              ]))),
                                                                          // const Padding(
                                                                          //   padding: EdgeInsets.fromLTRB(0.0, 15, 0.0, 10),
                                                                          //   child: Text("Do you want to unpin this ticket?",
                                                                          //       style:
                                                                          //           TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500)),
                                                                          // ),
                                                                          // Text(item.ticketId,
                                                                          //     style: const TextStyle(
                                                                          //         fontSize: 16.0, fontWeight: FontWeight.bold)),
                                                                          Row(
                                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                                              children: [
                                                                                TextButton(
                                                                                    onPressed: () {
                                                                                      _cubit.removePinTicket(item);
                                                                                      setState(() {});
                                                                                      Navigator.pop(context);
                                                                                    },
                                                                                    child: const Text("OK")),
                                                                                TextButton(
                                                                                    onPressed: () {
                                                                                      Navigator.pop(context);
                                                                                    },
                                                                                    child: const Text("CANCEL")),
                                                                                const SizedBox(width: 10)
                                                                              ])
                                                                        ]))));
                                                  },
                                                  backgroundColor:
                                                      Colors.redAccent,
                                                  foregroundColor: Colors.white,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  12.0),
                                                          topLeft:
                                                              Radius.circular(
                                                                  12.0)),
                                                  icon: Icons.push_pin,
                                                  label: translation(context)
                                                      .unpinTicket,
                                                )
                                              ],
                                            ),
                                            child: ItemTicket(
                                                ticket: item,
                                                onTap: () {
                                                  if (state.isPinTicket
                                                          .ticketId !=
                                                      '') {
                                                    Navigator.pushNamed(
                                                        context,
                                                        RoutePaths
                                                            .screen_ticketDetail,
                                                        arguments:
                                                            ArgDetailTicket(
                                                                id: item.id));
                                                  } else {
                                                    int id =
                                                        PreferenceUtils.getInt(
                                                                'idTicketPin') ??
                                                            -1;
                                                    String payload =
                                                        id.toString();
                                                    String newId = payload
                                                        .replaceAll('#', "");
                                                    Navigator.pushNamed(
                                                        context,
                                                        RoutePaths
                                                            .screen_ticketDetail,
                                                        arguments:
                                                            ArgDetailTicket(
                                                                id: int.parse(
                                                                    newId)));
                                                  }
                                                }),
                                          ),
                                      ]),
                                    ),
                                  ),
                                  const SizedBox.square(dimension: 5.0),
                                  OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10.0))),
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text(translation(context).cancel)),
                                  const SizedBox.square(dimension: 10),
                                ]));
                          }, listener: (context, state) {
                            if (state.status ==
                                StateStatus.closeDialogPinEmpty) {
                              Navigator.pop(context);
                            }
                          }),
                          // Positioned(
                          //   right: 0.0,
                          //   top: 6,
                          //   child: GestureDetector(
                          //     onTap: () => Navigator.pop(context),
                          //     child: const Align(
                          //         alignment: Alignment.topRight,
                          //         child: CircleAvatar(
                          //             radius: 14.0, backgroundColor: Colors.white, child: Icon(Icons.close, color: Colors.red))),
                          //   ),
                          // )
                        ])),
                  )),
            )));
  }

  Widget buildDialogMergeDelete() {
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        Future.delayed(const Duration(seconds: 1), () {
          if (state.listMerges.isNotEmpty) {
            _cubit.changeItemMerge(data: state.listMerges.first);
          }
        });
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  margin: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(translation(context).pleaseSelectAnOption,
                      style: const TextStyle(
                          fontSize: 16.0, fontWeight: FontWeight.w600))),
              TextButton(
                style: ButtonStyle(
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6.0),
                            side: const BorderSide(color: k9E9E9E)))),
                onPressed: () {
                  Navigator.pop(context);
                  dialogHandleDeleteTicket(context);
                },
                child: Text(translation(context)
                    .delete), //${translation(context).ticket}
              ),
              TextButton(
                style: ButtonStyle(
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6.0),
                            side: const BorderSide(color: k9E9E9E)))),
                child: Text(
                    '${translation(context).merge}'), //${translation(context).ticket}
                onPressed: () {
                  if (state.ticketMerges.length >= 2) {
                    Navigator.of(context).pop();
                    showDialog(
                      context: context,
                      builder: (context) {
                        return BlocProvider.value(
                            value: _cubit,
                            child: Center(
                                child: Material(
                                    color: Colors.white,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(18.0)),
                                    ),
                                    child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                40,
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.7,
                                        child: BlocBuilder<TicketsCubit,
                                                TicketsState>(
                                            builder: (context, state) {
                                          return Column(children: [
                                            Container(
                                                // padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 20.0),
                                                decoration: const BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                12.0)),
                                                    color: kWhiteColor),
                                                child: Column(children: [
                                                  Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 10.0),
                                                      child: Row(children: [
                                                        Expanded(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: InkWell(
                                                              child: const Icon(
                                                                  Icons
                                                                      .arrow_back),
                                                              onTap: () {
                                                                Navigator.of(
                                                                        context)
                                                                    .pop();
                                                              }),
                                                        )),
                                                        Expanded(
                                                            flex: 2,
                                                            child: Text(
                                                                translation(
                                                                        context)
                                                                    .mergeTicket,
                                                                style: TextStyleCustom
                                                                    .dynamicBoldTextStyle(
                                                                        fontSize:
                                                                            18.0),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center)),
                                                        Expanded(
                                                            child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        0.0),
                                                                alignment: Alignment
                                                                    .bottomRight,
                                                                child:
                                                                    TextButton(
                                                                        onPressed:
                                                                            () {
                                                                          showDialog(
                                                                              context: context,
                                                                              builder: (context) {
                                                                                return AlertDialog(
                                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                                                                    title: Row(children: [
                                                                                      Image.asset('assets/images/merge.png', width: 14.0, height: 14.0),
                                                                                      const SizedBox(
                                                                                        width: 6.0,
                                                                                      ),
                                                                                      Text(translation(context).mergeTicket, style: TextStyleCustom.dynamicBoldTextStyle(fontWeight: FontWeight.w600, fontSize: 16.0))
                                                                                    ]),
                                                                                    actions: [
                                                                                      TextButton(
                                                                                        onPressed: () async {
                                                                                          await _cubit.onMergeTicket();
                                                                                          _cubit.addItemMergesAndClear(isClearMerges: true);
                                                                                          if (context.mounted) {
                                                                                            Navigator.of(context).pop();
                                                                                            Navigator.of(context).pop();
                                                                                          }
                                                                                          await _cubit.changeTicketFilter(refresh: false, userMap: locator.get<UserLocator>().getUser(), id: locator.get<UserLocator>().getId(), time: _valueTime, filters: state.filter);
                                                                                          setState(() {
                                                                                            selectedItem = {};
                                                                                            isSelectItem = false;
                                                                                          });
                                                                                        },
                                                                                        child: Text(translation(context).submit),
                                                                                      ),
                                                                                      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(translation(context).cancel))
                                                                                    ],
                                                                                    content: Text(translation(context).alertMergeTicket, style: const TextStyle(fontSize: 14.0)));
                                                                              });
                                                                        },
                                                                        child: Text(
                                                                            translation(context)
                                                                                .merge,
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 16.0,
                                                                              decoration: TextDecoration.underline,
                                                                              color: kBlueColor,
                                                                            )).animate(effects: [
                                                                          FadeEffect(
                                                                              duration: 500.milliseconds)
                                                                        ]))))
                                                      ])),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: state.itemSelected ==
                                                            const Datas2.empty()
                                                        ? Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        4.0),
                                                            child: Text(
                                                                '\t\t*${translation(context).alertSelectMainTicket}',
                                                                style: const TextStyle(
                                                                    color:
                                                                        kredAccent)),
                                                          )
                                                        : Text(
                                                            "${translation(context).mainTicket} :",
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                  ),
                                                  if (state.itemSelected !=
                                                      const Datas2.empty())
                                                    Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                left: 8.0),
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Wrap(children: [
                                                          InputChip(
                                                              label: Text(
                                                                  '${state.itemSelected.ticketId}'),
                                                              onPressed: () {},
                                                              selected: true,
                                                              selectedColor:
                                                                  kThemeApp)
                                                        ]))
                                                ])),
                                            Expanded(
                                                child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 20.0),
                                                    child: ListView.builder(
                                                        itemBuilder:
                                                            (context, index) {
                                                          var item =
                                                              state.listMerges[
                                                                  index];
                                                          return ItemMerge(
                                                            mergeHome: true,
                                                            data: item,
                                                            onTap: () {
                                                              _cubit
                                                                  .changeItemMerge(
                                                                      data:
                                                                          item);
                                                            },
                                                            selected: state
                                                                .mergesSelected
                                                                .contains(item),
                                                          );
                                                        },
                                                        itemCount: state
                                                            .listMerges.length,
                                                        shrinkWrap: true)))
                                          ]);
                                        })))));
                      },
                    ).then((value) {
                      _cubit.changeItemMerge(close: true);
                    });
                  }
                },
              ),
              ((state.ticketMerges.length < 2))
                  ? Container(
                      padding: const EdgeInsets.only(top: 10.0),
                      alignment: Alignment.bottomLeft,
                      child: Text(
                          '\t\t\t*${translation(context).requiredTwoMerge}',
                          style: TextStyleCustom.dynamicBoldTextStyle(
                              fontWeight: FontWeight.w500,
                              textColor: kredAccent)),
                    )
                  : const SizedBox(),
              Container(
                  margin: const EdgeInsets.only(right: 15.0),
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                      child: Text(translation(context).cancel),
                      onPressed: () {
                        Navigator.of(context).pop();
                      }))
            ]),
          ),
        );
      },
    );
  }

  void dialogHandleDeleteTicket(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Center(
              child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            child: Column(children: [
                              Row(children: [
                                const Icon(FontAwesomeIcons.trash,
                                    color: Colors.red, size: 14.0),
                                const SizedBox(width: 5.0),
                                Text(translation(context).alertDeleteTicket,
                                    style: TextStyleCustom.dynamicBoldTextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600))
                              ]),
                              Padding(
                                  padding: const EdgeInsets.only(
                                      top: 10.0, left: 12.0),
                                  child: Text(translation(context)
                                      .alertTitleDeleteTheSelectedTickets))
                            ])),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          TextButton(
                              // style: ButtonStyle(backgroundColor: MaterialStateProperty.resolveWith((states) {
                              //   return Colors.green;
                              // })),
                              child: const Text("OK",
                                  style: TextStyle(color: Colors.black)),
                              onPressed: () async {
                                _cubit.removeMultipleTicket();
                                _cubit.addItemMergesAndClear(
                                    isClearMerges: true);
                                selectedItem = {};
                                isSelectItem = false;
                                Navigator.of(context).pop();
                              }),
                          TextButton(
                              // style: ButtonStyle(backgroundColor: MaterialStateProperty.resolveWith((states) {
                              //   if (states.contains(MaterialState.pressed)) {
                              //     return Colors.green;
                              //   }
                              //   return Colors.grey[200];
                              // })),
                              child: Text(translation(context).cancel,
                                  style: const TextStyle(color: Colors.black)),
                              onPressed: () {
                                //     datas.remove();
                                // setState(() {});
                                // });
                                Navigator.pop(context);
                              }),
                          const SizedBox(width: 5.0)
                        ])
                      ])));
        });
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
              _cubit.getTotalTicketCubit()
            ]);
          })
    ]));
  }

  dynamic _valueDepartmentSelected;
  String? _valuepriority;
  String? _valueChannel;

  TextEditingController controllerIdFilterAdvance = TextEditingController();
  TextEditingController controllerIdFilterModule = TextEditingController();

  Future showDialogFilter() async {
    // var start = dateTimeRange.start;
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return BlocProvider.value(
              value: _cubit,
              child: StatefulBuilder(builder: (context, setState) {
                return Animate(
                  child: SizedBox(
                      height: heightDialog,
                      child: _dialog(
                          color: Colors.grey[100],
                          widget: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 5.0),
                                        child: Text(translation(context).filter,
                                            style: TextStyle(
                                                fontSize: textLarge,
                                                fontWeight: FontWeight.w500))),
                                    // if (isSelectDateMost == null)
                                    Stack(children: [
                                      dropDownSelector(
                                          onChange: (newValue) {
                                            if (newValue == 'Tuỳ chỉnh' ||
                                                newValue == 'Custom') {
                                              print('isSelectDate $newValue');
                                              setState(() {
                                                isSelectDate = null;
                                              });
                                              showCustomeDialogRangePicker(
                                                  context, setState);
                                            } else {
                                              setState(() {
                                                isSelectDate =
                                                    newValue.toString();
                                              });
                                            }
                                          },
                                          hint: translation(context).date,
                                          onClear: () {
                                            setState(() {
                                              isSelectDate = null;
                                            });
                                          },
                                          menuItems: (selectedDate == null)
                                              ? date.map<
                                                      DropdownMenuItem<String>>(
                                                  (value) {
                                                  return DropdownMenuItem(
                                                      value: value,
                                                      child: Container(
                                                          height: 32,
                                                          width: 200,
                                                          color: Colors.white,
                                                          margin:
                                                              const EdgeInsets
                                                                  .only(
                                                                  bottom: 4),
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 4,
                                                                  horizontal:
                                                                      8),
                                                          child: Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  getStringListPicker(
                                                                      value),
                                                                  style: const TextStyle(
                                                                      fontSize:
                                                                          12),
                                                                ),
                                                                const Spacer(),
                                                                const SizedBox(
                                                                    width: 15,
                                                                    height: 15)
                                                              ])));
                                                }).toList()
                                              : [],
                                          value: isSelectDate),
                                      if (isSelectDate == null)
                                        Positioned(
                                            top: 9.0,
                                            left: 80,
                                            child: Container(
                                                constraints:
                                                    const BoxConstraints(
                                                        maxWidth: 235.0),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      InkWell(
                                                          onTap: () {
                                                            // pickDate().then((value) => setState(() {}));
                                                            showCustomeDialogRangePicker(
                                                                context,
                                                                setState);
                                                          },
                                                          child: Text(
                                                              selectedDate ??
                                                                  "")),
                                                      if (selectedDate != null)
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                resetTimeSearch();
                                                              });
                                                            },
                                                            child: const Padding(
                                                                padding: EdgeInsets
                                                                    .fromLTRB(
                                                                        4.0,
                                                                        4.0,
                                                                        15.0,
                                                                        4.0),
                                                                child: Icon(Icons
                                                                    .highlight_remove)))
                                                    ])))
                                    ]),
                                    Stack(
                                      children: [
                                        dropDownSelector(
                                            onChange: (newValue) {
                                              setState(() {
                                                isSelectDateMost =
                                                    newValue.toString();
                                              });
                                            },
                                            hint: translation(context)
                                                .dateMostUpdate,
                                            onClear: () {
                                              setState(() {
                                                isSelectDateMost = null;
                                              });
                                            },
                                            menuItems: dateOutCustom
                                                .map<DropdownMenuItem<String>>(
                                                    (value) {
                                              return DropdownMenuItem(
                                                  value: value,
                                                  child: Container(
                                                      height: 32,
                                                      width: 200,
                                                      color: Colors.white,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 4),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 4,
                                                          horizontal: 8),
                                                      child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              getStringListPicker(
                                                                  value),
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          12),
                                                            ),
                                                            const Spacer(),
                                                            const SizedBox(
                                                                width: 15,
                                                                height: 15)
                                                          ])));
                                            }).toList(),
                                            value: isSelectDateMost),
                                      ],
                                    ),
                                    Stack(
                                      children: [
                                        dropDownSelector(
                                            onChange: (newValue) {
                                              setState(() {
                                                isSelectNoDateMost =
                                                    newValue.toString();
                                              });
                                            },
                                            hint: translation(context)
                                                .dateNoMostUpdate,
                                            onClear: () {
                                              setState(() {
                                                isSelectNoDateMost = null;
                                              });
                                            },
                                            menuItems: dateOutCustom
                                                .map<DropdownMenuItem<String>>(
                                                    (value) {
                                              return DropdownMenuItem(
                                                  value: value,
                                                  child: Container(
                                                      height: 32,
                                                      width: 200,
                                                      color: Colors.white,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 4),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 4,
                                                          horizontal: 8),
                                                      child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              getStringListPicker(
                                                                  value),
                                                              style:
                                                                  const TextStyle(
                                                                      fontSize:
                                                                          12),
                                                            ),
                                                            const Spacer(),
                                                            const SizedBox(
                                                                width: 15,
                                                                height: 15)
                                                          ])));
                                            }).toList(),
                                            value: isSelectNoDateMost),
                                      ],
                                    ),
                                    _paddingDropDown(
                                      widget: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 2.0),
                                        child: TextFormField(
                                          controller: controllerIdFilterAdvance,
                                          onChanged: (string) {
                                            setState(() {});
                                          },
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: textSmall),
                                          textAlignVertical:
                                              TextAlignVertical.center,
                                          decoration: InputDecoration(
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4),
                                            hintText: ' ID Ticket',
                                            border: InputBorder.none,
                                            suffixIcon:
                                                (controllerIdFilterAdvance
                                                        .text.isNotEmpty)
                                                    ? GestureDetector(
                                                        onTap: () {
                                                          setState(() {
                                                            controllerIdFilterAdvance
                                                                .text = "";
                                                          });
                                                        },
                                                        child: const Icon(
                                                          size: 23.0,
                                                          Icons
                                                              .highlight_remove,
                                                          color: Colors.black,
                                                        ))
                                                    : const Icon(null),
                                            hintStyle: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                              fontSize: textMini,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    dropDownSelector(
                                      hint: translation(context).status,
                                      value: _valueStatus,
                                      onChange: (newValue) {
                                        setState(() {
                                          statusList.clear();
                                          statusList.add(newValue.toString());
                                          _valueStatus = newValue.toString();
                                          _cubit.status = _valueStatus;
                                          // _cubit.onUpdateDropDown();
                                        });
                                      },
                                      onClear: () {
                                        setState(() {
                                          _valueStatus = null;
                                          statusList.clear();
                                          // _cubit.onUpdateDropDown();
                                        });
                                      },
                                      menuItems: listStatus
                                          .map<DropdownMenuItem<String>>(
                                              (value) {
                                        return DropdownMenuItem(
                                            value: value,
                                            child: Container(
                                                padding: const EdgeInsets.only(
                                                    top: 4,
                                                    bottom: 4,
                                                    left: 0,
                                                    right: 8),
                                                height: 32,
                                                width: 200,
                                                decoration: const BoxDecoration(
                                                    color: Colors.white),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        FunctionCommon
                                                            .titleStatus(value),
                                                        style: const TextStyle(
                                                            fontSize: 12),
                                                      ),
                                                      const Spacer(),
                                                      Container(
                                                          width: 15,
                                                          height: 15,
                                                          color: (value ==
                                                                  "New")
                                                              ? colorStatus[0]
                                                              : (value ==
                                                                      "Open")
                                                                  ? colorStatus[
                                                                      1]
                                                                  : (value ==
                                                                          "Pending")
                                                                      ? colorStatus[
                                                                          2]
                                                                      : colorStatus[
                                                                          3])
                                                    ])));
                                      }).toList(),
                                    ),
                                    dropDownSelector(
                                      hint: translation(context).departmentst,
                                      value: _valueDepartmentSelected,
                                      onChange: (newValue) async {
                                        _valueDepartmentSelected = newValue;
                                        int teamId =
                                            _valueDepartmentSelected['team_id'];
                                        print('IDIDID: $teamId');
                                        _cubit.departmentId = teamId.toString();
                                        setState(() {});
                                      },
                                      onClear: () {
                                        setState(() {
                                          _valueDepartmentSelected = null;
                                        });
                                      },
                                      menuItems: _cubit.departments
                                          .map<DropdownMenuItem<Object>>((e) {
                                        return DropdownMenuItem(
                                            value: e,
                                            child: SizedBox(
                                              width: 200,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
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
                                              ),
                                            ));
                                      }).toList(),
                                    ),
                                    agentSelector(
                                      value: _nameRequesterSelected,
                                      id: idRequesterSelected,
                                      type: AGENT_REQUESTER,
                                      setState: setState,
                                    ),
                                    agentSelector(
                                      value: _nameAssigneeSelected,
                                      id: idAssigneeSelected,
                                      type: AGENT_ASSIGNEE,
                                      setState: setState,
                                    ),
                                    dropDownSelector(
                                      onChange: (newValue) {
                                        setState(() {
                                          _valuepriority = newValue.toString();
                                          _cubit.priority = _valuepriority;
                                        });
                                      },
                                      hint: translation(context).priority,
                                      onClear: () {
                                        setState(() {
                                          _valuepriority = null;
                                        });
                                      },
                                      menuItems: priorities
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
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4, horizontal: 0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  FunctionCommon.titlePriority(
                                                      value),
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
                                                          : (value == "Normal")
                                                              ? colorPriority[2]
                                                              : colorPriority[
                                                                  3],
                                                )
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      value: _valuepriority,
                                    ),
                                    dropDownSelector(
                                      onChange: (newValue) {
                                        setState(() {
                                          _valueChannel = newValue;
                                        });
                                      },
                                      hint: translation(context).channel,
                                      onClear: () {
                                        setState(() {
                                          _valueChannel = null;
                                        });
                                      },
                                      menuItems: _cubit.state.channels
                                          .map<DropdownMenuItem<String>>(
                                              (value) {
                                        return DropdownMenuItem(
                                            value: value.name,
                                            child: Container(
                                                height: 32,
                                                width: 200,
                                                color: Colors.white,
                                                margin: const EdgeInsets.only(
                                                    bottom: 4),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 4,
                                                        horizontal: 0),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        value.title ?? "",
                                                        style: const TextStyle(
                                                            fontSize: 12),
                                                      ),
                                                      const Spacer(),
                                                      SizedBox(
                                                          width: 15,
                                                          height: 15,
                                                          child:
                                                              FunctionCommon()
                                                                  .iconChannel(
                                                            value.name
                                                                ?.toLowerCase(),
                                                          ))
                                                    ])));
                                      }).toList(),
                                      value: _valueChannel,
                                    ),
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 20,
                                                  top: 10,
                                                  bottom: 8),
                                              child: _button(
                                                  text: translation(context)
                                                      .cancel,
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
                                                        filters: TicketsFilter
                                                            .yourUnresolved);
                                                    resetFilter();
                                                    _cubit.isHideTime(false);
                                                    Navigator.pop(context);
                                                    resetTimeSearch();
                                                  },
                                                  colortext: kBlackColor,
                                                  colorbutton:
                                                      Colors.grey.shade200)),
                                          ElevatedButton(
                                              onPressed: () {
                                                BlocProvider.of<
                                                            ShowHideBottomCubit>(
                                                        context)
                                                    .emitHide(true);
                                                String idFilterAdv =
                                                    controllerIdFilterAdvance
                                                        .text;
                                                _cubit.changeTicketFilter(
                                                    isSelectDate: isSelectDate,
                                                    isSelectDateMost:
                                                        isSelectDateMost,
                                                    isSelectNoDateMost:
                                                        isSelectNoDateMost,
                                                    timeEnd: timeEnd,
                                                    timeStart: timeStart,
                                                    refresh: false,
                                                    filters: TicketsCubit
                                                        .valueFilterSelected,
                                                    time: _valueTime,
                                                    userMap: locator
                                                        .get<UserLocator>()
                                                        .getUser(),
                                                    status: _valueStatus,
                                                    id: locator
                                                        .get<UserLocator>()
                                                        .getId(),
                                                    dataChannel: _valueChannel
                                                        ?.toLowerCase(),
                                                    isFilterAdvance: true,
                                                    assigneeId:
                                                        idAssigneeSelected,
                                                    idTicket:
                                                        (idFilterAdv.isEmpty)
                                                            ? null
                                                            : idFilterAdv,
                                                    departmentId:
                                                        (_valueDepartmentSelected !=
                                                                null)
                                                            ? _valueDepartmentSelected[
                                                                    'team_id']
                                                                .toString()
                                                            : null,
                                                    priority: _valuepriority,
                                                    requesterId:
                                                        idRequesterSelected);

                                                // _cubit.isHideTime(true);
                                                setState(() {
                                                  isSelectItem = false;
                                                  selectedItem = {};
                                                });
                                                _cubit.addItemMergesAndClear(
                                                    isClearMerges: true);
                                                Navigator.pop(context);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                shape: const StadiumBorder(),
                                                backgroundColor:
                                                    Colors.green[400],
                                              ),
                                              child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 5),
                                                  child: Text(
                                                      translation(context)
                                                          .submit,
                                                      style: const TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight
                                                              .w500)))),
                                          const Padding(
                                              padding:
                                                  EdgeInsets.only(right: 12))
                                        ])
                                  ])))),
                );
              }));
        });
  }

  //check enable filter advanced to hide/display badge
  bool _getStateFilterAdvanced() {
    var idFilterAdv = controllerIdFilterAdvance.text;
    List<dynamic> listCurrentState = [
      isSelectDate,
      isSelectDate,
      isSelectNoDateMost,
      timeEnd,
      timeStart,
      _valueTime,
      _valueStatus,
      _valueChannel,
      idAssigneeSelected,
      idFilterAdv.isEmpty ? null : '',
      _valueDepartmentSelected,
      _valuepriority,
      idRequesterSelected
    ];
    return (listCurrentState.any((element) => element != null)) ? true : false;
  }

  void showCustomeDialogRangePicker(
      BuildContext context, StateSetter setState) {
    showCustomDateRangePicker(
      context,
      dismissible: true,
      minimumDate: DateTime.now().subtract(const Duration(days: 1000)),
      maximumDate: DateTime.now().add(const Duration(days: 1130)),
      endDate: end,
      startDate: start,
      backgroundColor: Colors.white,
      primaryColor: kThemeApp,
      onApplyClick: (start, end) {
        setState(() {
          selectedDate =
              '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
          timeStart = '${start.day}/${start.month}/${start.year}';
          timeEnd = '${end.day}/${end.month}/${end.year}';
        });
      },
      onCancelClick: () {
        setState(() {
          end = null;
          start = null;
          resetTimeSearch();
        });
      },
    );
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

  late double heightDialog;
  static const int AGENT_REQUESTER = 1;
  static const int AGENT_ASSIGNEE = 0;

  Future<void> showDialogSearchAgent(BuildContext contextParams,
      TextEditingController controller, int type, Function setState) async {
    if (_valueDepartmentSelected == null) {
      if (type == AGENT_ASSIGNEE) {
        print("CALLED ASSIGNEEEEEEEEEEE=========================");
        // _cubit.fetchAgentByName(""); //init in initstate to get data in filter chart(chart screen)
      } else {
        _cubit.fetchRequester();
      }
    }
    await showDialog(
        barrierColor: Colors.transparent,
        context: contextParams,
        builder: (contextDialog) {
          return _dialog(
              color: Colors.white,
              widget: SizedBox(
                height: heightDialog + 26,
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
                              if (type == AGENT_REQUESTER) {
                                _cubit.fetchRequester(name: controller.text);
                                return;
                              }
                              _cubit.fetchAgentByName(controller.text);
                            },
                            controller: controller,
                            onChanged: (value) {
                              if (type == AGENT_REQUESTER) {
                                _cubit.fetchRequester(name: controller.text);
                                return;
                              }
                              _cubit.fetchAgentByName(controller.text);
                            },
                            decoration: InputDecoration(
                                labelText: translation(context).search,
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    if (type == AGENT_REQUESTER) {
                                      _cubit.fetchRequester(
                                          name: controller.text);
                                      return;
                                    }
                                    _cubit.fetchAgentByName(controller.text);
                                  },
                                  child: const Icon(Icons.search_sharp),
                                )))),
                    BlocBuilder<TicketsCubit, TicketsState>(
                        builder: (contextBuilder, state) {
                      Size size = MediaQuery.of(context).size;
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
                                                (_cubit.agents[index].id)
                                                    .toString();
                                            _nameAssigneeSelected =
                                                _cubit.agents[index].fullname;
                                          } else {
                                            idRequesterSelected =
                                                (_cubit.agents[index].id)
                                                    .toString();
                                            _nameRequesterSelected =
                                                _cubit.agents[index].fullname;
                                          }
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
                                              (_cubit.agents[index].avatar !=
                                                          null &&
                                                      _cubit.agents[index]
                                                              .avatar !=
                                                          "")
                                                  ? Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 8),
                                                      height: 30,
                                                      width: 30,
                                                      child: const Icon(
                                                          Icons.person))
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
                                                  SizedBox(
                                                    width: size.width * 0.6,
                                                    child: Text(
                                                      ShowHideInfo
                                                          .maskPhoneNumber(
                                                              _cubit
                                                                  .agents[index]
                                                                  .fullname),
                                                      style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 12),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 4,
                                                  ),
                                                  SizedBox(
                                                    width: size.width * 0.6,
                                                    child: Text(
                                                      _cubit.agents[index].email
                                                              .isNotEmpty
                                                          ? _cubit.agents[index]
                                                              .email
                                                          : "No email",
                                                      style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 12),
                                                    ),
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
  }

  _dialog({required color, required widget}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      child: Dialog(
          backgroundColor: color,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))),
          insetPadding:
              EdgeInsets.only(top: 10.h, bottom: 10, left: 10, right: 10),
          child: Container(
            padding: EdgeInsets.only(top: 20.0.h),
            decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15))),
            child: widget,
          )),
    );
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
        style: ElevatedButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor: colorbutton,
        ),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(text,
                style:
                    TextStyle(color: colortext, fontWeight: FontWeight.w500))));
  }

  Widget _paddingDropDown({required widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: Colors.white),
            borderRadius: BorderRadius.circular(5)),
        child: widget,
      ),
    );
  }

  Widget agentSelector(
      {required String? id,
      required String? value,
      required int type,
      required Function setState}) {
    return GestureDetector(
      onTap: () async {
        await showDialogSearchAgent(
          context,
          (type == AGENT_REQUESTER)
              ? _keySearchAgentRequester
              : _keySearchAgentAssignee,
          type,
          setState,
        );
        setState(() {});
      },
      child: Container(
        height: 40,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 20),
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    value != null
                        ? ShowHideInfo.maskPhoneNumber(value)
                        : (type == AGENT_REQUESTER
                            ? translation(context).requester
                            : translation(context).assignee),
                    style: TextStyle(
                        color: (value != null) ? Colors.black : Colors.grey,
                        fontSize: 12),
                  ),
                  const Spacer(),
                  Visibility(
                    visible: id != null,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (type == AGENT_REQUESTER) {
                            _nameRequesterSelected = null;
                            idRequesterSelected = null;
                          } else {
                            _nameAssigneeSelected = null;
                            idAssigneeSelected = null;
                          }
                        });
                      },
                      child: const Icon(Icons.highlight_remove_outlined),
                    ),
                  ),
                  const SizedBox(width: 9),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dropDownSelector({
    required Function(dynamic) onChange,
    required Function onClear,
    required dynamic value,
    required String hint,
    required List<DropdownMenuItem<Object>> menuItems,
  }) {
    return _paddingDropDown(
        widget: Row(children: [
      DropdownButtonHideUnderline(
          child: DropdownButton2(
              hint: Text(hint,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                      fontSize: textMini)),
              buttonStyleData: ButtonStyleData(
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(5))),
              dropdownStyleData: DropdownStyleData(
                  decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(5))),
              iconStyleData: IconStyleData(icon: Icon(null)),
              isExpanded: false,
              onChanged: (newValue) => onChange(newValue),
              value: value,
              items: menuItems)),
      const Spacer(),
      Visibility(
          visible: value != null,
          child: GestureDetector(
              onTap: () {
                onClear();
              },
              child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: const Icon(Icons.highlight_remove_outlined))))
    ]));
  }
}
