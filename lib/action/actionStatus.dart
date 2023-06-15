// ignore_for_file: sort_child_properties_last

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/components/text_customize.dart';

import '../libs/debounce.dart';
import '../libs/item_loading.dart';
import '../model/home/ticket/ticket/tags.dart';
import '../model/home/ticket/ticket/ticket_model.dart';
import '../utils/app_string.dart';

class actionChangeStatus {
  final txtLabelController = TextEditingController();
  final txtTagController = TextEditingController();
  final states = ValueNotifier<String>('');

  late TicketDetailCubit cubit;
  Timer? _debounce;
  FocusNode focusNode = FocusNode();
  void debouncing({required Function() function, int waitForMs = 1000}) {
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: waitForMs), function);
  }

  var debouncer = Debouncer();

  void _onSearchChange() {
    debouncing(
      function: () {
        print('get search from keyword: ${txtLabelController.text}');
        cubit.searchLabelsCubit(txtLabelController.text);
      },
    );
  }

  void _onSearchTag() {
    debouncing(
      function: () {
        print('get search from keyword: ${txtTagController.text}');
        cubit.searchTagCubit(txtTagController.text);
      },
    );
  }

  buildItemStatus(BuildContext context, List<dynamic> status, dynamic color,
      ValueNotifier<String> states) {
    var size = MediaQuery.of(context).size;
    return SizedBox(
      height: size.height * 0.25,
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return ValueListenableBuilder(
              builder: (context, value, child) {
                return GestureDetector(
                  onTap: () {
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //     SnackBar(content: Text(status[index].toString()F)));
                    states.value = status[index].toString();
                    Navigator.pop(context);
                  },
                  child: Container(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 5.0),
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        children: [
                          Text(status[index].toString()),
                          Container(
                            color: color[index],
                            height: 20.0,
                            width: 20.0,
                          )
                        ],
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      )),
                );
              },
              valueListenable: states,
            );
          },
          itemCount: status.length,
          shrinkWrap: true),
    );
  }

//no use
  dynamic showDialogStatusPriority(
      BuildContext context, String txt, Widget widget) {
    cubit = BlocProvider.of<TicketDetailCubit>(context);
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
                    child: DefaultTextStyle(
                        style: const TextStyle(color: Colors.black),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              child: Text(txt,
                                  style: const TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.only(
                                  top: 20.0, bottom: 15.0),
                            ),
                            const Divider(
                              thickness: 1,
                              indent: 20.0,
                              color: kBlackColor,
                              endIndent: 20.0,
                            ),
                            Container(
                              height:
                                  MediaQuery.of(context).size.height * 0.285,
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: widget,
                            )
                          ],
                        )),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4,
                    )),
              ),
            ),
          );
        });
  }

  dynamic actionshowDialogLabel(
      BuildContext context, String txt, List<dynamic> data, dynamic state,
      {int parent = 0}) {
    cubit = BlocProvider.of<TicketDetailCubit>(context);
    // bool loading = false;
    txtLabelController.clear();
    cubit.clearSearchLabel();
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
                  child: DefaultTextStyle(
                      style: const TextStyle(color: Colors.black),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Text(txt,
                                style: const TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold)),
                            alignment: Alignment.center,
                            padding:
                                const EdgeInsets.only(top: 20.0, bottom: 15.0),
                          ),
                          const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0),
                              child: Divider(
                                color: Colors.black,
                                thickness: 1.5,
                              )
                              // Card(
                              //   elevation: 0,
                              //   color: kF4F4F4,
                              //   child: Container(
                              //     // padding: const EdgeInsets.all(10.0),
                              //     child: TextFormField(
                              //       onChanged: (_) {
                              //         _onSearchChange();
                              //       },
                              //       controller: txtLabelController,
                              //       decoration: InputDecoration(
                              //           enabledBorder: const UnderlineInputBorder(
                              //             borderSide:
                              //                 BorderSide(color: kBlackColor),
                              //           ),
                              //           focusedBorder: const UnderlineInputBorder(
                              //             borderSide:
                              //                 BorderSide(color: kBlackColor),
                              //           ),
                              //           hintText: AppString.textSearch,
                              //           hintStyle:
                              //               const TextStyle(color: kCFCFCF),
                              //           suffixIcon: IconButton(
                              //             icon: const Icon(
                              //                 Icons.highlight_remove_sharp),
                              //             onPressed: () {
                              //               txtLabelController.clear();
                              //               _onSearchChange();
                              //             },
                              //           )),
                              //     ),
                              //   ),
                              // ),
                              ),
                          // loading == false
                          //     ? CircularProgressIndicator()
                          //     :
                          Container(
                              height:
                                  MediaQuery.of(context).size.height * 0.266,
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: BlocBuilder<TicketDetailCubit,
                                  TicketDetailState>(
                                builder: (contextt, state) {
                                  if (state.ticketstatus ==
                                      StatusDetail.failureSearch) {
                                    return Center(
                                      child: Text(
                                        AppString.textSearchFailNameContact,
                                        style: TextStyleCustom
                                            .dynamicLightTextStyle(
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    );
                                  }
                                  if (state.ticketstatus ==
                                      StatusDetail.loadingTag) {
                                    return ItemLoading(title: '');
                                  }
                                  if (state.ticketstatus ==
                                      StatusDetail.success) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 6.0),
                                      child: ListView(
                                          padding: EdgeInsets.zero,
                                          children: [
                                            if (state.labels.isEmpty)
                                              for (var item in data)
                                                GestureDetector(
                                                  onTap: () async {
                                                    if (item['childs'].isEmpty ||
                                                        item['childs'] ==
                                                            null ||
                                                        item['childs'] == 0 ||
                                                        item['childs'] == []) {
                                                      cubit.updateLabelTicketCubit(
                                                          idLabel: item['id'],
                                                          id: state.ticket.id,
                                                          label: state
                                                              .ticket
                                                              .getTicketLabel
                                                              .name,
                                                          newName:
                                                              item['name']);
                                                      cubit.selectLabel(
                                                          item['name']);
                                                      Navigator.pop(context);
                                                    } else {
                                                      Navigator.pop(context);
                                                      var list2 = await cubit
                                                          .getLabelsCubit(
                                                              parent:
                                                                  item['id']);
                                                      cubit.selectLabel(
                                                          item['name']);
                                                      cubit.changeIdLabel(
                                                          id: item['id']);

                                                      cubit.plusLevelLabel();

                                                      // ignore: use_build_context_synchronously
                                                      actionshowDialogLabel(
                                                          context,
                                                          item['name'],
                                                          list2,
                                                          state,
                                                          parent: item['id']);
                                                    }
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
                                                        Text(item['name']
                                                            .toString()),
                                                        (item['childs'] ==
                                                                    null ||
                                                                item['childs']
                                                                    .isEmpty)
                                                            ? const Icon(null)
                                                            : const Icon(Icons
                                                                .arrow_right)
                                                      ],
                                                    ),
                                                  ),
                                                )
                                            else if (state.labels.isNotEmpty)
                                              for (var item in state.labels)
                                                GestureDetector(
                                                  onTap: () async {
                                                    if (item['childs'].isEmpty ||
                                                        item['childs'] ==
                                                            null ||
                                                        item['childs'] == 0 ||
                                                        item['childs'] == []) {
                                                      cubit.updateLabelTicketCubit(
                                                          idLabel: item['id'],
                                                          id: state.ticket.id,
                                                          label: state
                                                              .ticket
                                                              .getTicketLabel
                                                              .name,
                                                          newName:
                                                              item['name']);
                                                      cubit.selectLabel(
                                                          item['name']);
                                                      Navigator.pop(context);
                                                    } else {
                                                      Navigator.pop(context);
                                                      var list2 = await cubit
                                                          .getLabelsCubit(
                                                              parent:
                                                                  item['id']);
                                                      cubit.selectLabel(
                                                          item['name']);
                                                      cubit.changeIdLabel(
                                                          id: item['id']);
                                                      cubit.plusLevelLabel();
                                                      // ignore: use_build_context_synchronously
                                                      actionshowDialogLabel(
                                                          context,
                                                          item['name'],
                                                          list2,
                                                          state,
                                                          parent: item['id']);
                                                    }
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
                                                        Text(item['name']
                                                            .toString()),
                                                        (item['childs'] ==
                                                                    null ||
                                                                item['childs']
                                                                    .isEmpty)
                                                            ? const Icon(null)
                                                            : const Icon(Icons
                                                                .arrow_right)
                                                      ],
                                                    ),
                                                  ),
                                                )
                                          ],
                                          shrinkWrap: true),
                                    );
                                  }
                                  return ItemLoading(title: ' ');
                                },
                              ))
                        ],
                      )),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4,
                  )),
            ),
          );
        }).whenComplete(() {
      return txtLabelController.text = '';
    });
  }

  dynamic actionshowDialogTag(BuildContext context, String txt) {
    cubit = BlocProvider.of<TicketDetailCubit>(context);
    bool loading = false;
    cubit.getTagsCubit().then((value) => loading = true);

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
                    child: DefaultTextStyle(
                        style: const TextStyle(color: Colors.black),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              child: Text(txt,
                                  style: const TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.bold)),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.only(
                                  top: 20.0, bottom: 15.0),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Card(
                                elevation: 0,
                                color: kF4F4F4,
                                child: TextFormField(
                                  onChanged: (_) {
                                    _onSearchTag();
                                  },
                                  controller: txtTagController,
                                  decoration: InputDecoration(
                                      enabledBorder: const UnderlineInputBorder(
                                        borderSide:
                                            BorderSide(color: kBlackColor),
                                      ),
                                      focusedBorder: const UnderlineInputBorder(
                                        borderSide:
                                            BorderSide(color: kBlackColor),
                                      ),
                                      hintText: AppString.textSearch,
                                      hintStyle:
                                          const TextStyle(color: kCFCFCF),
                                      suffixIcon: IconButton(
                                        icon: const Icon(
                                            Icons.highlight_remove_sharp),
                                        onPressed: () {
                                          txtTagController.clear();

                                          cubit.getTagsCubit();
                                        },
                                      )),
                                ),
                              ),
                            ),
                            Container(
                                height:
                                    MediaQuery.of(context).size.height * 0.266,
                                padding: const EdgeInsets.only(bottom: 15.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: BlocConsumer<TicketDetailCubit,
                                      TicketDetailState>(
                                    listener: (context, state) {
                                      print('listent ========' +
                                          state.ticketstatus.toString());
                                    },
                                    builder: (context, state) {
                                      if (state.ticketstatus ==
                                          StatusDetail.failureSearch) {
                                        return Center(
                                          child: Text(
                                            AppString.textSearchFailNameContact,
                                            style: TextStyleCustom
                                                .dynamicLightTextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        );
                                      }
                                      if (state.ticketstatus ==
                                          StatusDetail.loadingTag) {
                                        return ItemLoading(title: '');
                                      }
                                      if (state.ticketstatus ==
                                          StatusDetail.success) {
                                        return loading
                                            ? ListView.builder(
                                                padding: EdgeInsets.zero,
                                                itemBuilder: (context, index) {
                                                  return GestureDetector(
                                                    onTap: () {
                                                      var db = state.tags
                                                          .map((e) =>
                                                              Tags.fromJson(e))
                                                          .toList();
                                                      cubit.updateTagCubit(
                                                          tag: db[index],
                                                          idTag:
                                                              state.tags[index]
                                                                  ['id'],
                                                          idTicket:
                                                              state.ticket.id);
                                                      Navigator.pop(context);
                                                    },
                                                    child: Container(
                                                        color: Colors.white,
                                                        margin: const EdgeInsets
                                                                .symmetric(
                                                            horizontal: 20.0,
                                                            vertical: 5.0),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(10.0),
                                                        child: Row(
                                                          children: [
                                                            Text(state
                                                                .tags[index]
                                                                    ['name']
                                                                .toString()),
                                                            Container(
                                                              color: state
                                                                  .tags[index]
                                                                      ['color']
                                                                  .toString()
                                                                  .HextoColor(),
                                                              height: 20.0,
                                                              width: 20.0,
                                                            )
                                                          ],
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                        )),
                                                  );
                                                },
                                                itemCount: state.tags.length,
                                                shrinkWrap: true)
                                            : ItemLoading(title: ' ');
                                      }
                                      return ItemLoading(title: ' ');
                                    },
                                  ),
                                ))
                          ],
                        )),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4,
                    )),
              ),
            ),
          );
        }).whenComplete(() {
      return txtTagController.text = '';
    });
  }
}
