// ignore_for_file: sort_child_properties_last, use_build_context_synchronously, prefer_const_constructors

import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/debounce.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/component/shimmer.dart';
import '../../../../../accessories/size/scale_size.dart';
import '../../../../../action/actionStatus.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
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

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  @override
  void initState() {
    super.initState();
    auth.init(userMap);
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
          backgroundColor: kAppBar,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_backspace_rounded,
                color: kWhiteColor),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: _buildAppBar(context),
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
                return CupertinoAlertDialog(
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
            loadingWidget(title: AppString.textUpdating),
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
                    child: _ItemRow(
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
                  child: _ItemRow(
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
                                        List<dynamic> data =
                                            await cubit.getLabelsCubit();
                                        List<NestedMenuItem> nestedMenuItems =
                                            data
                                                .map((item) =>
                                                    NestedMenuItem.fromJson(
                                                        item))
                                                .toList();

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
                                  backgroundColor: kGreenColor,
                                  deleteIconColor: kWhiteColor,
                                  onDeleted: state.ticket.isDeleted == 0
                                      ? () async {
                                          var list =
                                              await cubit.getLabelsCubit();
                                          if (widget.checkPer!) {
                                            if (state
                                                .selectedLabels.isNotEmpty) {
                                              cubit.removeLabels();
                                            }
                                            List<dynamic> data =
                                                await cubit.getLabelsCubit();
                                            List<NestedMenuItem>
                                                nestedMenuItems = data
                                                    .map((item) =>
                                                        NestedMenuItem.fromJson(
                                                            item))
                                                    .toList();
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
            // _ItemRow(
            //     text: AppString.textEvents,
            //     widget: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text('Tư vấn(Meeting)',
            //             style: TextStyleCustom.dynamicRegularTextStyle(
            //               fontSize: 14.0,
            //             )),
            //         Text('2022-07-23 00:00 (2 days)',
            //             style: TextStyleCustom.dynamicRegularTextStyle(
            //                 fontSize: 14.0, textColor: k9E9E9E)),
            //         Text('Địa điểm: 271/10 An Dương Vương P3, Q5',
            //             style: TextStyleCustom.dynamicRegularTextStyle(
            //                 fontSize: 14.0, textColor: k9E9E9E)),
            //         Text('Ghi chú: Tư vẫn khách hàng',
            //             style: TextStyleCustom.dynamicRegularTextStyle(
            //                 fontSize: 14.0, textColor: k9E9E9E))
            //       ],
            //     )),
            // const SizedBox(
            //   height: 10,
            // ),
            // _ItemRow(
            //     text: AppString.textLinkticket,
            //     widget: Column(
            //       children: [
            //         _buildLinkTicket(
            //             'New',
            //             '#1941',
            //             '39 minutes ago',
            //             'Gọi điện hỗ trợ khách hàng ',
            //             'Chỉ định xử lí:',
            //             'Mặc định/Chế Anh',
            //             kNewStatus),
            //         Padding(
            //           padding: const EdgeInsets.only(top: 10.0),
            //           child: _buildLinkTicket(
            //               'Open',
            //               '#1992',
            //               '11 minutes ago',
            //               'Tư vấn chăm sóc khách hàng',
            //               'Chỉ định xử lí:',
            //               'Mặc định/Ngọc Thùy',
            //               kOpenStatus),
            //         ),
            //       ],
            //     ))
          ],
        ),
      ),
    );
  }

  bool checkCall = false;

  Future<void> handleCallAPI(
      BuildContext context, TicketDetailState state) async {
    if (checkCall == false) {
      try {
        checkCall = true;
        List<dynamic> data = await cubit.getLabelsCubit();
        List<NestedMenuItem> nestedMenuItems =
            data.map((item) => NestedMenuItem.fromJson(item)).toList();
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

  _ItemRow({required String text, required Widget widget}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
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

  _buildAppBar(BuildContext context) {
    return Column(
      children: [
        Container(
          color: kAppBar,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.07,
          child: Row(
            children: const [
              Expanded(
                flex: 5,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Properties',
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
