import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/subject_textFied.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../accessories/size/size.dart';
import '../../../../../bloc/close_chat/close_chat_cubit.dart';
import '../../../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../libs/item_loading.dart';
import '../../../../../libs/widgets/nested_category_dialog.dart';
import '../../../../../model/home/ticket/ticket/category.dart';
import '../../../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../../../model/user/User.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
import '../../../../home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import '../../../../home_screen/bottomNav/ticket/screen/screen_newTicket.dart';

class ScreenCloseChat extends StatefulWidget {
  ScreenCloseChat({
    super.key,
    this.flag = -1,
    this.idkey = '-1',
    this.id = -1,
    this.ticket = const Ticketdetail.empty(),
  });
  int flag;
  int id;
  String idkey;
  Ticketdetail ticket;
  @override
  State<ScreenCloseChat> createState() => _ScreenCloseChatState();
}

class _ScreenCloseChatState extends State<ScreenCloseChat> {
  late CloseChatCubit cubit;

  TextEditingController controller = TextEditingController();
  TextEditingController controllerRequester = TextEditingController();

  Map<int, String> pris = {
    1: AppString.textUrgent,
    2: AppString.textHigh,
    3: AppString.textNormal,
    4: AppString.textLow
  };

  final colorPri = [
    kUrgentPriority,
    kHighPriority,
    kNormalPriority,
    kLowPriority
  ];
  Map<String, String> status = {
    "new": AppString.textNew,
    "open": AppString.textOpen,
    "pending": AppString.textPending,
    "solved": AppString.textSolved
  };

  final colorStatus = [kNewStatus, kOpenStatus, kPendingStatus, kSolvedStatus];
  @override
  void initState() {
    super.initState();
    cubit = context.read<CloseChatCubit>();
    cubit.fetchTicketClose(ticket: widget.ticket);
    // cubit.getTags();
    cubit.initCloseChat();
    // cubit.getCategorysCubit();
  }

  // @override
  // void dispose() {
  //   // TODO: implement dispose
  //   // cubit.close();
  //   super.dispose();
  // }

  bool visibility = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CloseChatCubit, CloseChatState>(
      listener: (context, state) {
        if (state.stateStatus == StatusClose.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppString.existsData('tag'))));
        }
        if (state.stateStatus == StatusClose.createFailed) {
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Create ticket failure'),
                content: Text(state.messenger),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // .popUntil(ModalRoute.withName("/chat_page"));
                        // Navigator.popUntil(
                        //     context, ModalRoute.withName('/chat_page'));
                      },
                      child: const Text('OK'))
                ],
              );
            },
          );
        }
      },
      builder: (context, state) {
        if (state.stateStatus == StatusClose.loading) {
          loadingWidget(
            title: 'Loading...',
          );
        }
        if (state.stateStatus == StatusClose.success) {
          return buildBody(state, context);
          // }
          // return Scaffold(
          //     appBar: AppBar(
          //       title: const Text('Close Chat'),
          //       centerTitle: true,
          //       elevation: 0,
          //       actions: <Widget>[
          //         GestureDetector(
          //           onTap: () {
          //             //dosomething
          //           },
          //           child: ButtonBar(
          //             children: [
          //               (state.hasData == false)
          //                   ? SizedBox()
          //                   : InkResponse(
          //                       child: const Text('Create'),
          //                       onTap: () {
          //                         showDialog(
          //                           context: context,
          //                           builder: (context) {
          //                             return CupertinoAlertDialog(
          //                               title: const Text("Create Ticket"),
          //                               content: const Text(
          //                                   "Do you want close chat and create ticket?"),
          //                               actions: [
          //                                 TextButton(
          //                                     onPressed: () async {
          //                                       Future.wait([
          //                                         cubit.createChat(
          //                                             title: state.ticket.title,
          //                                             category: int.tryParse(
          //                                                 state.idCate),
          //                                             idAgent: state
          //                                                 .ticket.assignAgent,
          //                                             idRequester:
          //                                                 state.ticket.requester,
          //                                             idTicket: state.ticket.id,
          //                                             priority:
          //                                                 state.ticket.priority,
          //                                             status:
          //                                                 state.ticket.status),
          //                                         cubit.closeChat(
          //                                             int.parse(widget.chat))
          //                                       ]);

          //                                       Navigator.of(context).popUntil(
          //                                           (route) => route.isFirst);
          //                                     },
          //                                     child: const Text('OK')),
          //                                 TextButton(
          //                                     onPressed: () {
          //                                       Navigator.pop(context);
          //                                       cubit.setTitleSubjectFirst();
          //                                     },
          //                                     child: const Text('CANCEL'))
          //                               ],
          //                             );
          //                           },
          //                         );
          //                       },
          //                     )
          //             ],
          //           ),
          //         )
          //       ],
          //       backgroundColor: kThemeApp,
          //     ),
          //     body: Padding(
          //         padding: const EdgeInsets.symmetric(
          //             vertical: 10.0, horizontal: 10.0),
          //         child: buildSuccess(context, state)));
        }
        return buildBody(state, context);
      },
    );
  }

  String dataTitle = '';
  Scaffold buildBody(CloseChatState state, BuildContext context) {
    getLocale().then((value) {
      if (value.languageCode == 'vi') {
        dataTitle = 'Phiếu';
      } else {
        dataTitle = 'Ticket';
      }
    });
    return Scaffold(
        appBar: AppBar(
          title: Text(
            (state.ticket.ticketId == "")
                ? translation(context).closeChat
                : '$dataTitle ${state.ticket.ticketId}',
            style: TextStyle(fontSize: textMedium, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          elevation: 0,
          actions: <Widget>[
            ButtonBar(
              children: [
                (widget.flag == 1)
                    ? const SizedBox()
                    : InkResponse(
                        child: Text(translation(context).create),
                        onTap: () {
                          showDialog(                             
                            context: context,
                            builder: (contextt) {
                              return AlertDialog(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                title:
                                    Text(translation(context).createdTickets),
                                content:
                                    Text(translation(context).alertCloseChat),
                                actions: [
                                  TextButton(
                                      onPressed: () async {
                                        Navigator.pop(contextt);
                                        await Future.wait([
                                          cubit.createChat(
                                              idCate: state.onTapCategoryId,
                                              title: state.ticket.title,
                                              category:
                                                  int.tryParse(state.idCate),
                                              idRequester:
                                                  state.ticket.requester,
                                              idTicket: widget.id,
                                              priority: state.ticket.priority,
                                              idAgent: state.ticket.assignAgent,
                                              status: state.ticket.status),
                                          cubit.nofitiCloseChat(widget.idkey)
                                        ]).whenComplete(() {
                                          Navigator.of(context).popUntil(
                                              (route) => route.isFirst);
                                        });
                                      },
                                      child: Text(translation(context).submit)),
                                  TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        cubit.setTitleSubjectFirst();
                                      },
                                      child: Text(translation(context).cancel))
                                ],
                              );
                            },
                          );
                        },
                      )
              ],
            )
          ],
        ),
        body: Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
            child: buildSuccess(context, state)));
  }

  Widget buildSuccess(BuildContext context, CloseChatState state) {
    return Stack(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              itemColumn(context, title: "Subject", function: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return BlocProvider.value(
                      value: cubit,
                      child: dialogSubject(data: state.ticket.title),
                    );
                  },
                );
              },
                  state: state,
                  widget: state.ticket.title.isNotEmpty
                      ? TextFormField(
                          readOnly: true,
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return BlocProvider.value(
                                  value: cubit,
                                  child:
                                      dialogSubject(data: state.ticket.title),
                                );
                              },
                            );
                          },
                          controller: controller..text = state.ticket.title)
                      : divider()),
              itemColumn(context, title: "Requester", function: () {
                buildActionRequest(
                    context: context,
                    textController2: controllerRequester,
                    title: translation(context).requester,
                    state: state);
              },
                  state: state,
                  widget: state.ticket.requesterInfo.fullname.isEmpty ||
                          state.ticket.requesterInfo.fullname.contains('Unknow')
                      ? divider()
                      : Text(state.ticket.requesterInfo.fullname)),
              itemColumn(context, title: "Assign", function: () {
                dialogAssigneeCreate(state: state, contextt: context);
              },
                  state: state,
                  widget: state.ticket.getTicketAssign.fullname.isEmpty ||
                          state.ticket.getTicketAssign.fullname
                              .contains('Unknow')
                      ? divider()
                      : Text(state.ticket.getTicketAssign.fullname)),
              itemColumn(context, title: "Priority", function: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      var dataPri = pris.values.toList();
                      return Dialog(
                          backgroundColor: kF4F4F4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.0)),
                          child: SizedBox(
                              height: 290,
                              width: 300,
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.only(
                                          top: 20.0, bottom: 15.0),
                                      child: Text(translation(context).priority,
                                          style: const TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.0),
                                      child: Divider(color: Colors.black),
                                    ),
                                    // const Text('Priority'),
                                    Expanded(
                                        child: ListView.builder(
                                            itemBuilder: (context, index) {
                                              return GestureDetector(
                                                  onTap: () {
                                                    print(
                                                        '${pris.keys.toList()[index]}');
                                                    cubit.namePriority(pris.keys
                                                        .toList()[index]);
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Container(
                                                      color: Colors.white,
                                                      margin: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 20.0,
                                                          vertical: 5.0),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10.0),
                                                      child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(FunctionCommon
                                                                .titlePriority(
                                                                    dataPri[
                                                                        index])),
                                                            Container(
                                                                color: colorPri[
                                                                    index],
                                                                height: 20.0,
                                                                width: 20.0)
                                                          ])));
                                            },
                                            itemCount: pris.length,
                                            shrinkWrap: true))
                                  ])));
                    });
              },
                  state: state,
                  widget: state.ticket.priority == -1
                      ? divider()
                      : Container(
                          height: 20.0,
                          child: ItemPriority(
                              selectedRadioPriority:
                                  state.ticket.priority.toString()),
                        )
                  // Container(
                  //     padding: const EdgeInsets.symmetric(
                  //         vertical: 5.0, horizontal: 12.0),
                  //     decoration: BoxDecoration(
                  //         color: buildColor(
                  //             context, namePriority(state.ticket.priority)),
                  //         borderRadius: const BorderRadius.all(
                  //             Radius.circular(20.0))),
                  //     child: Text(namePriority(state.ticket.priority)),
                  //   )
                  ),
              itemColumn(context, title: "Category", function: () async {
                cubit.removeSelectedCategories();
                // List<NestedCategoryItem> list = await cubit.getCategorysCubit();
                List<NestedCategoryItem> nestedMenuItems = state.categorys;
                // .map((item) => NestedCategoryItem.fromJson(item))
                // .toList();
                // ignore: use_build_context_synchronously
                showDialog(
                    barrierDismissible: false,
                    context: context,
                    builder: (BuildContext context) {
                      return BlocProvider.value(
                          value: cubit,
                          child: NestedCategoryPage(
                              state: state, menuItems: nestedMenuItems));
                    });
              },
                  state: state,
                  widget: Text(
                      FunctionCommon.textCategory([
                        if (state.onTapCategory.isNotEmpty)
                          for (var category in state.onTapCategory) category
                        else ...[
                          if (state.ticket.getTicketCategory.childrenLevel1.name
                              .isEmpty)
                            '-',
                          if (state.ticket.getTicketCategory.childrenLevel1.name
                              .isNotEmpty)
                            state.ticket.getTicketCategory.childrenLevel1.name,
                          if (state.ticket.getTicketCategory.childrenLevel2.name
                              .isNotEmpty)
                            state.ticket.getTicketCategory.childrenLevel2.name,
                          if (state.ticket.getTicketCategory.childrenLevel3.name
                              .isNotEmpty)
                            state.ticket.getTicketCategory.childrenLevel3.name
                        ]
                      ]),
                      maxLines: 10,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: textSmall,
                      ))),
              itemColumn(context, title: "Status", function: () {
                showDialog(
                    context: context,
                    builder: (context) {
                      // var dataStatus = status.values.toList();
                      var dataStatus = status.values.toList();
                      return Dialog(
                          backgroundColor: kF4F4F4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.0)),
                          child: Container(
                              height: 290,
                              width: 300,
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.only(
                                          top: 20.0, bottom: 15.0),
                                      child: Text(translation(context).status,
                                          style: const TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.0),
                                      child: Divider(color: Colors.black),
                                    ),
                                    // const Text('Priority'),
                                    Expanded(
                                        child: ListView.builder(
                                            itemBuilder: (context, index) {
                                              return GestureDetector(
                                                  onTap: () {
                                                    cubit.editNameStatus(
                                                        dataStatus[index]);
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: Container(
                                                      color: Colors.white,
                                                      margin: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 20.0,
                                                          vertical: 5.0),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10.0),
                                                      child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(FunctionCommon
                                                                .titleStatus(
                                                                    dataStatus[
                                                                        index])),
                                                            Container(
                                                                color:
                                                                    colorStatus[
                                                                        index],
                                                                height: 20.0,
                                                                width: 20.0)
                                                          ])));
                                            },
                                            itemCount: dataStatus.length,
                                            shrinkWrap: true))
                                  ])));
                    });
              },
                  state: state,
                  widget: state.ticket.status.isEmpty
                      ? divider()
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 2.0, horizontal: 6.0),
                          decoration: BoxDecoration(
                              color: buildColor(context, state.ticket.status),
                              borderRadius: const BorderRadius.all(
                                  Radius.circular(20.0))),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(
                              FunctionCommon.titleStatus(state.ticket.status),
                              style: const TextStyle(
                                  fontSize: 10.0, color: kWhiteColor),
                            ),
                            const Icon(Icons.highlight_remove_sharp,
                                color: kWhiteColor, size: 14.0)
                          ]))),
              itemColumn(context, title: "Tag", function: () {
                _buildActionTag(context, state);
              },
                  state: state,
                  widget: state.ticket.tags.isNotEmpty
                      ? Wrap(
                          children: [
                            for (var i in state.ticket.tags)
                              Container(
                                margin: const EdgeInsets.only(
                                    left: 2.0, bottom: 2.0),
                                decoration: BoxDecoration(
                                    color: i.color.HexToColor(),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(20.0))),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 3.0, horizontal: 12.0),
                                child: Text(i.name,
                                    style: const TextStyle(color: kWhiteColor)),
                              )
                          ],
                        )
                      : divider()),
            ],
          ),
        ),
      ),
      if (state.stateStatus == StatusClose.loading)
        loadingWidget(
          title: 'Loading...',
        )
    ]);
  }

  buildColor(BuildContext context, var value) {
    dynamic color;
    if (value == AppString.textOpen) {
      color = kOpenStatus;
    } else if (value == AppString.textSolved) {
      color = kSolvedStatus;
    } else if (value == AppString.textNew) {
      color = kNewStatus;
    } else if (value == AppString.textPending) {
      color = kPendingStatus;
    } else if (value == AppString.textMidesk) {
      color = kMideskTag;
    } else if (value == AppString.textMiCXM) {
      color = kMiCXMTag;
    } else if (value == AppString.textMiPCX) {
      color = kMiPBXTag;
    } else if (value == AppString.textMisscall) {
      color = kMisscallTag;
    } else if (value == AppString.textUrgent) {
      color = kUrgentPriority;
    } else if (value == AppString.textHigh) {
      color = kHighPriority;
    } else if (value == AppString.textNormal) {
      color = kNormalPriority;
    } else if (value == AppString.textLow) {
      color = kLowPriority;
    } else {
      color = KOther;
    }
    return color;
  }

  dialogAssigneeCreate(
      {required BuildContext contextt,
      required CloseChatState state,
      TextEditingController? editingController}) {
    var size = MediaQuery.of(context).size;
    bool loading = false;
    cubit.fetchDepartmentsCubit().then((value) => loading = true);
    return showGeneralDialog(
        context: contextt,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(contextt).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: BlocProvider.value(
              value: cubit,
              child: BlocBuilder<CloseChatCubit, CloseChatState>(
                builder: (context, state) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kF4F4F4,
                      ),
                      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                  margin: const EdgeInsets.only(bottom: 10.0),
                                  alignment: Alignment.center,
                                  child: Text(translation(context).assignee,
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold))),
                              // Card(
                              //   elevation: 0,
                              //   color: kF4F4F4,
                              //   child: Container(
                              //     padding:
                              //         const EdgeInsets.symmetric(horizontal: 10.0),
                              //     child: TextFormField(
                              //       controller: editingController,
                              //       decoration: InputDecoration(
                              //           hintText: AppString.textSearch,
                              //           hintStyle: const TextStyle(color: kCFCFCF),
                              //           suffixIcon: IconButton(
                              //             icon: const Icon(Icons.search),
                              //             onPressed: () {},
                              //           )),
                              //     ),
                              //   ),
                              // )
                              const Divider(
                                  thickness: 1.0, color: Colors.black38),
                              SizedBox(
                                height: size.height * 0.4,
                                child: loading == true
                                    ? ListView.builder(
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context, index) {
                                          return Card(
                                            child: ListTile(
                                              onTap: () async {
                                                var data = await cubit
                                                    .fetchAgentByDepartmentsCubit(
                                                        id: state.departments[
                                                            index]['team_id']);
                                                Navigator.pop(context);
                                                // ignore: use_build_context_synchronously
                                                dialogAgent(
                                                  id: state.departments[index]
                                                      ['team_id'],
                                                  context: context,
                                                  // state: state,
                                                  data: data,
                                                );
                                              },
                                              title: Text(
                                                state.departments[index]
                                                        ['team_name']
                                                    .toString(),
                                                style: const TextStyle(
                                                  color: kAppBar,
                                                  fontSize: 16.0,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              leading: CircleAvatar(
                                                  backgroundColor: Colors.amber,
                                                  child: Text(state
                                                      .departments[index]
                                                          ['team_name']
                                                      .toString()[0])),
                                              subtitle: Text(
                                                "${state.departments[index]['countAgent']}\tMembers",
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              //     trailing: const Icon(Icons.arrow_right_sharp),
                                            ),
                                          );
                                        },
                                        itemCount: state.departments.length,
                                        shrinkWrap: true,
                                      )
                                    : const Center(
                                        child: CircularProgressIndicator(
                                            color: kThemeApp)),
                              ),
                              TextButton(
                                  onPressed: () {
                                    cubit.changeAssign(
                                        id: locator.get<UserLocator>().getId(),
                                        data: locator
                                            .get<UserLocator>()
                                            .getUser()
                                            .data_user
                                            .fullname); //assign dung agent_id

                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    translation(context).takeme,
                                    style: const TextStyle(color: Colors.blue),
                                  ))
                            ],
                          )),
                    ),
                  );
                },
              ),
            ),
          );
        });
  }

  dialogAgent(
      {required BuildContext context,
      required int id,
      // required TicketNewState state
      required List<dynamic> data}) {
    cubit.fetchAgentByDepartmentsCubit(id: id);
    showGeneralDialog(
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
                  color: '#F4F4F4'.HexToColor(),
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
                          margin: const EdgeInsets.only(bottom: 10.0),
                          alignment: Alignment.center,
                          child: const Text(
                            'Agent',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Divider(thickness: 1.0, color: Colors.black26),
                        // Card(
                        //   elevation: 0,
                        //   color: '#F4F4F4'.HextoColor(),
                        //   child: Container(
                        //     padding: EdgeInsets.symmetric(horizontal: 10.0),

                        //     //    padding: const EdgeInsets.all(10.0),
                        //     child: TextFormField(
                        //       decoration: InputDecoration(
                        //           hintText: 'Search',
                        //           hintStyle:
                        //               TextStyle(color: '#CFCFCF'.HextoColor()),
                        //           suffixIcon: IconButton(
                        //             color: Colors.green,
                        //             icon: const Icon(Icons.search),
                        //             onPressed: () {},
                        //           )),
                        //     ),
                        //   ),
                        // ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  itemBuilder: (context, index) {
                                    return Card(
                                      child: ListTile(
                                        onTap: () {
                                          cubit.changeAssign(
                                              data: data[index]['fullname'],
                                              id: data[index]['id']);
                                          Navigator.pop(context);
                                        },
                                        title: Text(
                                          data[index]['fullname'] ??
                                              "null name",
                                          style: TextStyle(
                                            color: '#69BC86'.HexToColor(),
                                            fontSize: 16.0,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        leading: CircleAvatar(
                                            backgroundColor: Colors.red,
                                            child: Text(data[index]['fullname']
                                                .toString()[0])),
                                        subtitle: Text(
                                          data[index]['email'] ?? "null email",
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  },
                                  itemCount: data.length,
                                  shrinkWrap: true,
                                ),
                              ),
                              const SizedBox(height: 16.0)
                            ],
                          ),
                        ),
                      ],
                    )),
              ),
            ),
          );
        });
  }

  buildActionRequest(
      {required BuildContext context,
      required String title,
      required CloseChatState state,
      required TextEditingController textController2}) {
    cubit = BlocProvider.of<CloseChatCubit>(context);
    bool loading = false;
    cubit.fetchRequester().then((value) => loading = true);

    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocProvider.value(
              value: cubit,
              child: Center(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Container(
                          decoration: const BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15.0)),
                              color: kF4F4F4),
                          padding:
                              const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                          child: DefaultTextStyle(
                              style: const TextStyle(),
                              child:
                                  BlocBuilder<CloseChatCubit, CloseChatState>(
                                      builder: (context, state) {
                                return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        title.toString(),
                                        style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 18.0,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Card(
                                        elevation: 0,
                                        color: kF4F4F4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          // padding: const EdgeInsets.all(10.0),
                                          child: TextFormField(
                                            controller: textController2,
                                            onChanged: (_) {
                                              // _onSearchChange(textController);
                                            },
                                            // controller: txtQuery,
                                            decoration: InputDecoration(
                                                hintText:
                                                    translation(context).search,
                                                hintStyle: const TextStyle(
                                                    color: kCFCFCF),
                                                suffixIcon: IconButton(
                                                  icon:
                                                      const Icon(Icons.search),
                                                  onPressed: () {
                                                    // cubit.setLoading(true);
                                                    BlocProvider.of<
                                                                TicketDetailCubit>(
                                                            context)
                                                        .searchContactsCubit(
                                                            data:
                                                                textController2
                                                                    .text);
                                                    //     .then((value) =>
                                                    //         cubitDetails.setLoading(false));
                                                  },
                                                )),
                                          ),
                                        ),
                                      ),
                                      BlocBuilder<CloseChatCubit,
                                          CloseChatState>(
                                        builder: (context, state) {
                                          // if (state.ticketstatus == StatusDetail.success) {
                                          return loading == false
                                              ? SizedBox(
                                                  height: 400,
                                                  child: Center(
                                                      child: ItemLoading(
                                                    title: '',
                                                  )),
                                                )
                                              : SizedBox(
                                                  height: 400,
                                                  child: ListView.builder(
                                                    padding: EdgeInsets.zero,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return Card(
                                                        child: ListTile(
                                                          onTap: () {
                                                            cubit.changNameRequester(
                                                                state
                                                                    .request
                                                                    .data[index]
                                                                    .fullname,
                                                                id: state
                                                                    .request
                                                                    .data[index]
                                                                    .id);
                                                            // cubit
                                                            //     .changeRequest(
                                                            //         ticket: state.ticket,
                                                            //         name: state.contacts
                                                            //             .data[index].fullname,
                                                            //         idAgent: state.contacts
                                                            //             .data[index].id)
                                                            //     .whenComplete((t(
                                                            //         ticket: state.ticket,
                                                            //         name: state.contacts
                                                            //             .data[index].fullname,
                                                            //         idAgent: state.contacts
                                                            //             .data[index].id)
                                                            //     .whenComplete(() {
                                                            //   // cubit.changeIdRequester(
                                                            //   //     idRequest: state
                                                            //   //         .contacts.data[index].id);
                                                            // });
                                                            Navigator.pop(
                                                                context);
                                                          },
                                                          title: Text(
                                                            state
                                                                .request
                                                                .data[index]
                                                                .fullname,
                                                            style:
                                                                const TextStyle(
                                                              color: kAppBar,
                                                              fontSize: 16.0,
                                                            ),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          leading: CircleAvatar(
                                                            backgroundColor:
                                                                Colors.blue,
                                                            child: (state
                                                                        .request
                                                                        .data[
                                                                            index]
                                                                        .fullname !=
                                                                    null)
                                                                ? Text(state
                                                                    .request
                                                                    .data[index]
                                                                    .fullname[0]
                                                                    .toString())
                                                                : const Text(
                                                                    '1'),
                                                          ),
                                                          subtitle: state
                                                                      .request
                                                                      .data[
                                                                          index]
                                                                      .email ==
                                                                  ""
                                                              ? Text(translation(
                                                                      context)
                                                                  .noEmail)
                                                              : Text(
                                                                  state
                                                                      .request
                                                                      .data[
                                                                          index]
                                                                      .email,
                                                                  maxLines: 2,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                ),
                                                        ),
                                                      );
                                                    },
                                                    itemCount: state
                                                        .request.data.length,
                                                    shrinkWrap: true,
                                                  ),
                                                );
                                        },
                                      ),
                                      Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8.0),
                                          child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text(''),
                                                TextButton(
                                                    onPressed: () async {
                                                      cubit.changeIdRequester(
                                                          data: locator
                                                              .get<
                                                                  UserLocator>()
                                                              .getId());
                                                      cubit.changNameRequester(
                                                          locator
                                                              .get<
                                                                  UserLocator>()
                                                              .getUser()
                                                              .data_user
                                                              .fullname,
                                                          id: locator
                                                              .get<
                                                                  UserLocator>()
                                                              .getId());
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text(
                                                        translation(context)
                                                            .takeme,
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.blue)))
                                              ]))
                                    ]);
                              }))))));
        });
  }

  _buildActionTag(BuildContext context, CloseChatState state) {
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
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kF4F4F4,
                      ),
                      child: DefaultTextStyle(
                          style: const TextStyle(color: Colors.black),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.only(top: 20.0, bottom: 0.0),
                              child: const Text("Tag",
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Card(
                                elevation: 0,
                                color: kF4F4F4,
                                child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0),
                                    child: const Divider(
                                      thickness: 1.5,
                                      color: Colors.black26,
                                    )
                                    // child: TextFormField(
                                    //   controller: edittingSearch,
                                    //   decoration: InputDecoration(
                                    //       hintText: AppString.textSearch,
                                    //       hintStyle: TextStyle(color: kCFCFCF),
                                    //       suffixIcon: IconButton(
                                    //         icon: Icon(Icons.search),
                                    //         onPressed: () {},
                                    //       )),
                                    // ),
                                    ),
                              ),
                            ),
                            SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.267,
                                child: Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 15.0),
                                    child: BlocProvider.value(
                                        value: cubit,
                                        child: _buildItemTag(context, state))))
                          ])))));
        });
  }

  _buildItemTag(BuildContext context, CloseChatState state) {
    return ListView(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      children: [
        for (final item in state.tags)
          GestureDetector(
            onTap: () {
              cubit.changeTag(
                  tag: item, idTag: '${item.idTag}', colorTag: item.color);
              print('on Tap' + item.name);
              Navigator.pop(context);
            },
            child: Container(
                color: Colors.white,
                margin:
                    const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item.name.toString()),
                    Container(
                      color: item.color.toString().HexToColor(),
                      height: 20.0,
                      width: 20.0,
                    )
                  ],
                )),
          ),
      ],
    );
  }

  namePriority(int data) {
    if (data == 0) {
      return 'Urgent';
    }
    if (data == 1) {
      return 'High';
    }
    if (data == 2) {
      return 'Normal';
    }
    if (data == 3) {
      return 'Low';
    }
    return 'No';
  }

  String titleItem(String title) {
    switch (title) {
      case "Subject":
        return translation(context).subject;
      case "Requester":
        return translation(context).requester;
      case "Assign":
        return translation(context).assignee;
      case "Priority":
        return translation(context).priority;
      case "Category":
        return translation(context).category;
      case "Status":
        return translation(context).status;
      default:
        return title;
    }
  }

  Widget itemColumn(BuildContext context,
      {required String title,
      TextEditingController? controller,
      required CloseChatState state,
      required VoidCallback function,
      required Widget widget}) {
    controller?.text = state.subject;
    return Container(
        margin: const EdgeInsets.only(top: 14.0),
        padding: const EdgeInsets.only(top: 8.0),
        child: InkWell(
            onTap: function,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Padding(
                    padding: const EdgeInsets.only(bottom: 8.0, top: 3.0),
                    child: Text(titleItem(title),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: k9E9E9E))),
                IconPlus()
              ]),
              widget
            ])));
  }

  divider() {
    return const Text('-');
  }

  Icon IconPlus() {
    return const Icon(
      Icons.add,
      size: 15,
      color: k9E9E9E,
    );
  }
}
