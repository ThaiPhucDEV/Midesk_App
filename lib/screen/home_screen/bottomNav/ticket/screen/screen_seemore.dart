// ignore_for_file: sort_child_properties_last, use_build_context_synchronously, prefer_const_constructors, avoid_returning_null_for_void

import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/utils/action/debounce.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/navigation/router.dart';
import '../../../../../components/text_customize.dart';
import '../../../../../utils/accessories/size/scale_size.dart';
import '../../../../../utils/accessories/size/size.dart';
import '../../../../../utils/action/actionStatus.dart';
import '../../../../../model/user/user_locator.dart';
import '../../../../../service/service_location.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/funtion_common.dart';
import '../../../../../utils/translateError.dart';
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
    return BlocConsumer<TicketDetailCubit, TicketDetailState>(
      listener: (context, state) {
        if (state.ticketStatus == StatusDetail.noInternet) {
          showDialog(
              context: context,
              builder: (context) => Container(
                    color: Colors.black26.withOpacity(0.2),
                    child: CupertinoAlertDialog(
                      title: Text(FunctionCommon.getAlert(state.mess)),
                      actions: [
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("OK"))
                      ],
                      content: Center(
                          child: Text(
                        TranslateError.changeLanguageError(state.mess),
                        style: TextStyleCustom.dynamicLightTextStyle(
                            // fontStyle: FontStyle.italic,
                            fontSize: 13,
                            fontWeight: FontWeight.w300),
                      )),
                    ),
                  ));
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! > 0) {
              Navigator.pop(context, [state.changeLabel]);
            }
          },
          child: WillPopScope(
            onWillPop: () async => true,
            child: Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.keyboard_backspace_rounded, color: kWhiteColor),
                    onPressed: () {
                      Navigator.pop(context, [state.changeLabel]);
                    },
                  ),
                  title: _buildAppBar(context, state),
                ),
                body: buildBody(context)),
          ),
        );
      },
    );
  }

  showLoadingIndicator(String text) {
    return Stack(children: [
      Container(
        alignment: Alignment.center,
        height: 200,
        width: 200,
      ),
      AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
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
    return BlocConsumer<TicketDetailCubit, TicketDetailState>(listenWhen: (previous, current) {
      return current.ticketStatus == StatusDetail.exitsTagLabel;
    }, listener: (context, state) {
      if (state.ticketStatus == StatusDetail.exitsTagLabel) {
        timer.run(() {
          showDialog(
              context: context,
              builder: (contextt) {
                return AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                          style: const TextStyle(fontStyle: FontStyle.normal),
                        ),
                      ),
                    ));
              });
        }, milisecon: 50);
      }
    }, builder: (context, state) {
      if (state.ticketStatus == StatusDetail.loading) {
        return LoadingShimmer.loadingShimmer(type: TypeLoading.seemoreTicket);
      }
      if (state.ticketStatus == StatusDetail.failure) {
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
      if (state.ticketStatus == StatusDetail.success) {
        return buidSuccess(state, context);
      }

      return Stack(
        children: [
          buidSuccess(state, context),
          if (state.ticketStatus == StatusDetail.loadingImage) LoadingWidget(title: translation(context).loading),
          if (state.ticketStatus == StatusDetail.loadingData)
            Scaffold(
              backgroundColor: Color.fromARGB(179, 17, 16, 16),
              body: Center(
                child: Container(
                  height: 200,
                  width: 300,
                  child: Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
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
                                        padding: const EdgeInsets.only(right: 5.0),
                                        child: ItemTag(
                                            isDeleted: state.ticket.isDeleted,
                                            checkPer: auth.IsEdit('timeline'),
                                            id: widget.id.toString(),
                                            state: state,
                                            tagg: state.ticket.tags[index],
                                            idTag: state.ticket.tags[index].idTag,
                                            itemtag: state.ticket.tags[index].name));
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
                              action.actionshowDialogTag(context, AppString.textTag);
                            }
                          }
                        : null,
                    icon: const Icon(
                      Icons.add_circle_outline,
                      size: 15,
                      color: Colors.blue,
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
                                        List<NestedMenuItem> data = await cubit.getLabelsCubit();
                                        List<NestedMenuItem> nestedMenuItems = data;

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
                                            if (state.selectedLabels.isNotEmpty) {
                                              cubit.removeLabels();
                                            }
                                            List<NestedMenuItem> data = await cubit.getLabelsCubit();
                                            List<NestedMenuItem> nestedMenuItems = data;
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
                                  label: Text(state.ticket.getTicketLabel.name, style: const TextStyle(color: kWhiteColor))),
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
                        Icons.add_circle_outline,
                        size: 15,
                        color: Colors.blue,
                      ))
                  : Container()
            ]),
            Row(
              children: [
                Text("${translation(context).links}:", style: TextStyle(fontSize: textSmall, fontWeight: FontWeight.bold)),

                // if (state.ticket.ticketLink.getListTicketLink.isEmpty) Text('\t(${translation(context).linkTicketEmpty})')
              ],
            ),
            (state.ticket.ticketLink.getListTicketLink.isNotEmpty)
                ? Container(
                    color: Colors.white,
                    padding: EdgeInsets.only(top: 10.0),
                    height: MediaQuery.of(context).size.height * 0.6,
                    width: MediaQuery.of(context).size.width - 20,
                    child: Scrollbar(
                      controller: scrollBar,
                      thumbVisibility: true,
                      child: ListView(
                        physics: AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.only(top: 10.0),
                        controller: scrollBar,
                        // padding: EdgeInsets.zero,
                        children: [
                          for (var i in state.ticket.ticketLink.getListTicketLink)
                            ItemTicket(
                              title: i.title,
                              ticketId: i.ticketId.replaceAll('#', ''),
                              datecreate: i.datecreate,
                              stringCategory: i.stringCategory,
                              channel: i.channel,
                              contentSystem: i.getTicketsComment.contentSystem,
                              id: i.id,
                              status: i.status,
                              fullnameAssign: i.assignee.nameAssign,
                              fullnameContact: i.requesterInfo.fullname,
                              hasView: true,
                              isDeleted: 1,
                              ticket: i.title,
                              type: 's',
                              onTap: () {
                                Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                                    arguments: ArgDetailTicket(id: i.id));
                              },
                              types: i.types,
                              content: i.getTicketsComment.content,
                              priority: i.priority,
                              indexx: 1,
                            )
                        ],
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 60.0),
                    child: EmptyData(height: 80, width: 80),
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
        child: Text(FunctionCommon.titlePriority(value), style: TextStyle(color: color, fontSize: 10.0)));
  }

  bool checkCall = false;

  Future<void> handleCallAPI(BuildContext context, TicketDetailState state) async {
    if (checkCall == false) {
      try {
        checkCall = true;
        List<NestedMenuItem>? nestedMenuItems = await cubit.getLabelsCubit();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return BlocProvider.value(
              value: cubit,
              child: NestedMenuPage(menuItems: nestedMenuItems ?? [], cubit: state),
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

  _buildLinkTicket(String status, String id, String minutes, String title, String action, String nameAssignee, Color color) {
    return Container(
      decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0)), color: kEBEBEB),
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
                        style: const TextStyle(color: Colors.white, fontSize: 12.0),
                      ),
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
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
                  style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0),
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              title,
              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500, color: kBlackColor),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: Text(action, style: const TextStyle(color: kBlackColor)),
              ),
              Text(nameAssignee, style: const TextStyle(fontWeight: FontWeight.w500, color: k242424))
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
                    style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500, color: kWhiteColor),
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
