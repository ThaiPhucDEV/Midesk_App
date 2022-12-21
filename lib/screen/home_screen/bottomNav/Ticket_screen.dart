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
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_dropdown.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../action/actionDialogAssignee.dart';
import '../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../libs/item_loading.dart';
import '../../../main.dart';
import 'ticket/screen/screen_newTicket.dart';

class TicketScreen extends StatefulWidget {
  TicketScreen({Key? key}) : super(key: key);

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  ScrollController controller = ScrollController();
  final authorize = Authorize();
  late TicketsCubit _bloc;
  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);

  @override
  void initState() {
    super.initState();
    ticketbegin = DateFormat('dd/MM/yy').format(DateTime.now());
    ticketend = DateFormat('dd/MM/yy').format(DateTime.now());
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    authorize.init(userMap);
    _bloc = BlocProvider.of<TicketsCubit>(context);
    _bloc.loadTickets(id: id, refresh: true);
    _bloc.getTotalTicketcubit();
    _bloc.fetchDepartmentsCubit();

    controller = ScrollController()..addListener(_scrollListener);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    controller.removeListener(_scrollListener);
  }

// ignore: prefer_typing_uninitialized_variables
  void _scrollListener() {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    print(controller.position.extentAfter);
    if (controller.position.extentAfter < 500) {
      _bloc.loadTickets(id: id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            title: _buildAppBar(state),
            backgroundColor: kAppBar,
            actions: [
              IconButton(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 0.0, 8.0),
                  icon: SvgPicture.asset(
                    "assets/icon/filter.svg",
                    height: 20.0,
                    color: kWhiteColor,
                  ),
                  onPressed: () {
                    return _showdialog(context);
                    // ticketDropdownKey.currentContext.callTap();
                  })
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.green,
            onPressed: () {
              Navigator.push(
                context,
                CupertinoPageRoute(
                    builder: (context) => const NewTicketScreen()),
              ).whenComplete(() {
                setState(() {});
              });
            },
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  _buildAppBar(TicketsState state) {
    if (state.status == StateStatus.loading) {
      return const Text(
        AppString.textLoading,
        style: TextStyle(fontSize: 15.0, color: kWhiteColor),
      );
    }
    if (state.status == StateStatus.success) {
      return Item_DropDown(value: state.filter, value2: state.dataTotal);
    }
  }

  _buildBody(TicketsState state) {
    var data = User.fromJson(userMap);
    var id = data.data_user.agent_id;
    return Column(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              authorize.IsViewDepartment('type')
                  ? const SizedBox()
                  : Container(
                      color: kF4F4F4,
                      padding: const EdgeInsets.symmetric(
                          vertical: 10.0, horizontal: 12.0),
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
                                      child: Icon(Icons.people_alt_sharp)),
                                  Flexible(
                                    flex: 5,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0),
                                      child: Text(
                                        state.department,
                                        style: const TextStyle(
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ),
                                  ),
                                  const Flexible(
                                      child: Icon(Icons.arrow_drop_down))
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Future.delayed(Duration.zero, () {
                                  _bloc.fetchAgentByDepartmentsCubit(
                                      id: state.idDepartment);
                                  _actionAgent(context: context, state: state);
                                });
                              },
                              child: (state.department == "Department")
                                  ? const Text('')
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        const Flexible(
                                            child: Icon(Icons.person)),
                                        Flexible(
                                          flex: 5,
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4.0),
                                              child: Text(
                                                state.agent,
                                                // AppString.textAgent,
                                                style: const TextStyle(
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              )),
                                        ),
                                        const Flexible(
                                            child: Icon(Icons.arrow_drop_down))
                                      ],
                                    ),
                            ),
                          )
                        ],
                      )),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    BlocProvider.of<TicketsCubit>(context)
                        .loadTickets(refresh: true, id: id);
                  },
                  child: BlocBuilder<TicketsCubit, TicketsState>(
                    builder: (context, state) {
                      if (state.status == StateStatus.loading) {
                        return ItemLoading(
                          title: AppString.textLoadingWait,
                        );
                      }
                      if (state.status == StateStatus.success) {
                        return _buildTicketsLoaded(state);
                      }
                      if (state.status == StateStatus.failure) {
                        return const Center(
                          child: Text(
                              'Mất kết nối với internet\n   Xin hãy kiểm tra lại!'),
                        );
                      } else {
                        // return Text('initializing');
                        return ItemLoading(title: AppString.textLoading);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  _buildTicketsLoaded(TicketsState state) {
    return ListView.builder(
      // physics: BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20.0),
      controller: controller,
      itemBuilder: (context, index) {
        if (index == state.tickets.data.length) {
          if (BlocProvider.of<TicketsCubit>(context).canLoadmore) {
            return const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Align(
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    color: kThemeApp,
                  )),
            );
          } else {
            return Container(
                padding: const EdgeInsets.all(10.0),
                alignment: Alignment.center,
                child: const Text(
                  'No more ticket to load!',
                  style: TextStyle(
                    fontSize: 16.0,
                  ),
                ));
          }
        }

        var item = state.tickets.data[index];
        return ItemTicket(
            indexx: index,
            ticket: item.title,
            contentSystem: item.getTicketsComment!.contentSystem,
            channel: item.channel,
            status: item.status,
            fullnameAssign: item.getTicketsAssign!.fullname,
            fullnameContact: item.getTicketContact.fullname,
            type: item.type,
            priority: item.priority,
            title: item.title,
            id: item.id,
            ticketId: item.ticketId,
            content: item.getTicketsComment!.content,
            datecreate: item.getTicketsComment!.datecreate);
      },
      shrinkWrap: true,
      itemCount: state.tickets.data.length + 1,
    );
  }

  void _showdialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Center(
            child: Dialog(
              backgroundColor: Colors.grey[100],
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.only(
                  top: 10, bottom: 10, left: 10, right: 10),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(5))),
                child: Align(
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(width: 1, color: Colors.white),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: TextFormField(
                                style: TextStyle(fontSize: textMini),
                                readOnly: true,
                                controller: txtdate,
                                decoration: InputDecoration(
                                    suffixIcon: Transform.translate(
                                        offset: const Offset(0, 0),
                                        child:
                                            const Icon(Icons.arrow_drop_down)),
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: TextFormField(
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
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                    value: _valuestatus,
                                    onChanged: (newValue) {
                                      setState(() {
                                        _valuestatus = newValue.toString();
                                      });
                                    },
                                    items: listtrangthai.map((Newvalue) {
                                      return DropdownMenuItem(
                                        value: Newvalue,
                                        child: Container(
                                          alignment: Alignment.centerLeft,
                                          child: Chip(
                                            backgroundColor: Colors.white,
                                            deleteIconColor: Colors.green,
                                            label: Text(
                                              Newvalue,
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                                    MaterialTapTargetSize
                                                        .padded,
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
                                                      style: TextStyle(
                                                          fontSize: textMini),
                                                    ),
                                                    Text(
                                                      map['email'],
                                                      style: TextStyle(
                                                          overflow: TextOverflow
                                                              .ellipsis,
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                                      style: TextStyle(
                                                          fontSize: textMini),
                                                    ),
                                                    Text(
                                                      map['email'],
                                                      style: TextStyle(
                                                          overflow: TextOverflow
                                                              .ellipsis,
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

                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   children: [
                                              //     Text(map['name']),
                                              //     Text(
                                              //       map['email'],
                                              //       style: TextStyle(
                                              //           color: Colors.grey),
                                              //     )
                                              //   ],
                                              // ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 5),
                          child: Container(
                            height: 42,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(width: 1, color: Colors.white),
                                borderRadius: BorderRadius.circular(5)),
                            child: StatefulBuilder(
                              builder: (context, setState) => ButtonTheme(
                                child: DropdownButtonHideUnderline(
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
                                        _valueoldestupdate =
                                            newValue.toString();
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
                                              style:
                                                  TextStyle(fontSize: textMini),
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
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  right: 20, top: 10, bottom: 8),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    Navigator.pop(context);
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
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: textSmall),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  // side: BorderSide(color: Colors.black, width: 0.6),
                                  primary: Colors.grey[400],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 10, bottom: 8, right: 20, left: 7),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    Navigator.pop(context);
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: Text(
                                    'Submit',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        fontSize: textSmall),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                    shape: const StadiumBorder(),
                                    primary: Colors.green[400]),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
  }

  _showdialogpickertime(BuildContext context) {
    showDialog(
        context: context,
        builder: ((BuildContext context) {
          return Dialog(
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20))),
            insetPadding:
                const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.7,
              width: MediaQuery.of(context).size.width * 0.8,
              decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15))),
              child: Align(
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
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  Navigator.pop(context);
                                  // ticketbegin = '';
                                  // ticketend = '';
                                });
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                shape: const StadiumBorder(),
                                // side: BorderSide(color: Colors.black, width: 0.6),
                                primary: Colors.grey[400],
                              ),
                            ),
                          ),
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
            ),
          );
        }));
  }

  _actionDepartment(BuildContext context, TicketsState state) {
    var size = MediaQuery.of(context).size;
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
                            AppString.textDepartment,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          color: kF4F4F4,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: txtassignee,
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: const TextStyle(color: kCFCFCF),
                                  suffixIcon: IconButton(
                                    color: Colors.green,
                                    icon: const Icon(Icons.search),
                                    onPressed: () {},
                                  )),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(bottom: 15.0),
                          height: size.height * 0.42,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Card(
                              child: ListTile(
                                onTap: () {
                                  // state.copyWith(department: 'ssss');
                                  context.read<TicketsCubit>().reloadName(
                                        data: state.departments[index]
                                                ['team_name']
                                            .toString(),
                                      );
                                  context
                                      .read<TicketsCubit>()
                                      .getTicketByDepartmentCubit(
                                          id: state.departments[index]
                                              ['team_id']);

                                  _bloc.realoadData(
                                      state.departments[index]['team_id']);
                                  // _bloc.fetchAgentByDepartmentsCubit(
                                  //     id: state.departments[index]['team_id']);
                                  // Future.delayed(Duration(seconds: 2), () {});
                                  // setState(() {
                                  //   txtdepartment.text =
                                  //       dataAssignee[index].createby.toString();
                                  // });

                                  Navigator.pop(context);
                                },
                                title: Text(
                                  state.departments[index]['team_name'],
                                  // dataAssignee[index].createby.toString(),
                                  style: TextStyle(
                                    color: '#69BC86'.HextoColor(),
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: const CircleAvatar(
                                    backgroundColor: Colors.amber),
                                subtitle: Text(
                                  state.departments[index]['team_name']
                                      .toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            itemCount: state.departments.length,
                            shrinkWrap: true,
                          ),
                        ),
                      ],
                    )),
              ),
            ),
          );
        });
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
                                      state.agents[index]['firstname'] ??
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
