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
        // cubit.searchLabelsCubit(txtLabelController.text);
      },
    );
  }

  void _onSearchTag(String query) {
    debouncing(
        function: () {
          print('get search from keyword: ${txtTagController.text}');
          cubit.searchTagCubit(query);
        },
        waitForMs: 1000);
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
                                  onChanged: (value) {
                                    if (value.isEmpty) {
                                      cubit.getTagsCubit();
                                    }
                                    _onSearchTag(value);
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
                                        return Column(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8.0),
                                              child: Center(
                                                child: Text(
                                                  AppString
                                                      .textSearchFailNameContact,
                                                  style: TextStyleCustom
                                                      .dynamicLightTextStyle(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 24.0),
                                                  child: Text(
                                                    'Suggest',
                                                    style: TextStyleCustom
                                                        .dynamicLightTextStyle(
                                                            fontStyle: FontStyle
                                                                .italic,
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w400),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Expanded(child: buildSuccess(state))
                                          ],
                                        );
                                      }
                                      if (state.ticketstatus ==
                                          StatusDetail.loadingTag) {
                                        return ItemLoading(title: '');
                                      }
                                      if (state.ticketstatus ==
                                          StatusDetail.success) {
                                        return loading
                                            ? buildSuccess(state)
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

  ListView buildSuccess(TicketDetailState state) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              var db = state.tags;
              cubit.updateTagCubit(
                  tag: db[index],
                  idTag: state.tags[index].idTag,
                  idTicket: state.ticket.id);
              Navigator.pop(context);
            },
            child: Container(
                color: Colors.white,
                margin:
                    const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  children: [
                    Text(state.tags[index].name.toString()),
                    Container(
                      color: state.tags[index].color.toString().HextoColor(),
                      height: 20.0,
                      width: 20.0,
                    )
                  ],
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                )),
          );
        },
        itemCount: state.tags.length,
        shrinkWrap: true);
  }
}
