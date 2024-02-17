import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../accessories/size/size.dart';
import '../../../../../accessories/style/HexColor.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../model/home/contacts/ticket_contact.dart';
import '../item_ticket/item_merge.dart';

class buildMerge extends StatefulWidget {
  buildMerge({super.key, required this.id});
  String id;
  @override
  State<buildMerge> createState() => _buildMergeState();
}

class _buildMergeState extends State<buildMerge> {
  late TicketDetailCubit _cubit;
  final ValueNotifier<List<Datas2>> merges = ValueNotifier<List<Datas2>>([]);
  final ValueNotifier<Datas2> selected = ValueNotifier<Datas2>(const Datas2.empty());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
  }

  bool checkboxContent = true;
  bool checkboxEvent = true;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
      return StatefulBuilder(builder: (context, setState) {
        return ValueListenableBuilder(
            valueListenable: merges,
            builder: (context, value, child) {
              print("values $value");
              return Center(
                  child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kBackGroundParentChild,
                      ),
                      width: MediaQuery.of(context).size.width - 40,
                      height: MediaQuery.of(context).size.height * 0.7,
                      padding: const EdgeInsets.all(20),
                      child: DefaultTextStyle(
                          style: const TextStyle(),
                          child: Material(
                              child: Container(
                                  color: kBackGroundParentChild,
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: IconButton(
                                                icon: const Icon(Icons.keyboard_backspace_rounded),
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                }),
                                          ),
                                        ),
                                        Flexible(
                                          flex: 2,
                                          child: Text("${translation(context).mergeTicket} ${state.ticket.ticketId}",
                                              textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w500, fontSize: textMedium)),
                                        ),
                                        merges.value.length > 1
                                            ? Expanded(
                                                child: Align(
                                                  alignment: Alignment.centerRight,
                                                  child: TextButton(
                                                      child: Text(translation(context).merge,
                                                          style: const TextStyle(
                                                              fontSize: 16.0, decoration: TextDecoration.underline, color: kBlueColor),
                                                          textAlign: TextAlign.center),
                                                      onPressed: () {
                                                        if (selected.value.id == 0) {
                                                          _cubit.alertSelectMerge(false);
                                                        } else {
                                                          if (merges.value.length >= 2) {
                                                            _cubit.changeSizeTicketMerge(true);
                                                            showDialog(
                                                              context: context,
                                                              barrierDismissible: false,
                                                              builder: (context) {
                                                                return buildDialogMerge(value, context, state);
                                                              },
                                                            ).then((value) {
                                                              // Navigator.of(context)
                                                              //     .pop();
                                                            });
                                                          } else {
                                                            _cubit.changeSizeTicketMerge(false);
                                                          }
                                                        }
                                                      }).animate(
                                                    effects: [
                                                      FadeEffect(duration: 1.0.seconds),
                                                      // ScaleEffect(begin: Offset.zero,end:Offset(1,1),),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : Expanded(child: SizedBox())
                                      ],
                                    ),
                                    // Padding(
                                    //   padding:
                                    //       const EdgeInsets.only(top: 10.0),
                                    //   child: Row(
                                    //     children: [
                                    //       Container(
                                    //         width: 140.0,
                                    //         margin:
                                    //             const EdgeInsets.symmetric(
                                    //                 vertical: 5.0),
                                    //         decoration: BoxDecoration(
                                    //             border: Border.all(
                                    //                 color: Colors.black,
                                    //                 width: 1.0)),
                                    //         child:
                                    //             DropdownButtonHideUnderline(
                                    //                 child: DropdownButton2(
                                    //           hint: Padding(
                                    //             padding:
                                    //                 const EdgeInsets.only(
                                    //                     left: 5.0),
                                    //             child: Text(
                                    //               AppString.textRequester,
                                    //               style: TextStyle(
                                    //                 fontSize: 12.0,
                                    //                 color: Theme.of(context)
                                    //                     .hintColor,
                                    //               ),
                                    //             ),
                                    //           ),
                                    //           items: itemsRequester
                                    //               .map((itemm) =>
                                    //                   DropdownMenuItem<
                                    //                       String>(
                                    //                     value: itemm,
                                    //                     child: SizedBox(
                                    //                       width: MediaQuery.of(
                                    //                                   context)
                                    //                               .size
                                    //                               .width *
                                    //                           0.15,
                                    //                       child: Text(
                                    //                         itemm,
                                    //                         style:
                                    //                             const TextStyle(
                                    //                           fontSize:
                                    //                               13.0,
                                    //                         ),
                                    //                       ),
                                    //                     ),
                                    //                   ))
                                    //               .toList(),
                                    //           value: selectedValue,
                                    //           onChanged: (value) {
                                    //             setState(() {
                                    //               selectedValue =
                                    //                   value as String;
                                    //             });
                                    //           },
                                    //           buttonHeight: 25.0,
                                    //           itemHeight: 35.0,
                                    //         )),
                                    //       ),
                                    //       Container(
                                    //         width: 180.0,
                                    //         margin: const EdgeInsets.only(
                                    //             bottom: 5.0,
                                    //             top: 5.0,
                                    //             left: 5.0),
                                    //         decoration: BoxDecoration(
                                    //             border: Border.all(
                                    //                 color: Colors.black,
                                    //                 width: 1.0)),
                                    //         child:
                                    //             DropdownButtonHideUnderline(
                                    //                 child: DropdownButton2(
                                    //           hint: Container(
                                    //             padding:
                                    //                 const EdgeInsets.only(
                                    //                     left: 0),
                                    //             child: Text(
                                    //               'Nguyễn Thị Thu Thảo',
                                    //               overflow:
                                    //                   TextOverflow.ellipsis,
                                    //               style: TextStyle(
                                    //                 fontSize: 12.0,
                                    //                 color: Theme.of(context)
                                    //                     .hintColor,
                                    //               ),
                                    //             ),
                                    //           ),
                                    //           items: itemsName
                                    //               .map((itemm) =>
                                    //                   DropdownMenuItem<
                                    //                       String>(
                                    //                     value: itemm,
                                    //                     child: SizedBox(
                                    //                       width: MediaQuery.of(
                                    //                                   context)
                                    //                               .size
                                    //                               .width *
                                    //                           0.28,
                                    //                       child: Text(
                                    //                         itemm,
                                    //                         style:
                                    //                             const TextStyle(
                                    //                           fontSize:
                                    //                               13.0,
                                    //                         ),
                                    //                       ),
                                    //                     ),
                                    //                   ))
                                    //               .toList(),
                                    //           value: selectedValue,
                                    //           onChanged: (value) {
                                    //             setState(() {
                                    //               selectedValue =
                                    //                   value as String;
                                    //             });
                                    //           },
                                    //           buttonHeight: 25.0,
                                    //           itemHeight: 45.0,
                                    //         )),
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 15.0),
                                      child: Divider(thickness: 1.0, color: Colors.black),
                                    ),
                                    SizedBox(
                                        height: 30.0,
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
                                              side: const BorderSide(color: Colors.grey),
                                              checkColor: Colors.white,
                                              value: checkboxContent,
                                              activeColor: Colors.green,
                                              // activeColor: Colors.white,
                                              onChanged: (data) {
                                                setState(() {
                                                  checkboxContent = data!;
                                                  print("CHECKBOX $checkboxContent");
                                                });
                                              },
                                            ),
                                            Text(translation(context).getAllContentOfTicket, style: const TextStyle(fontWeight: FontWeight.w500)),
                                          ],
                                        )),
                                    SizedBox(
                                      height: 30.0,
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
                                            side: const BorderSide(color: Colors.grey),
                                            checkColor: Colors.white,
                                            value: checkboxEvent,
                                            activeColor: Colors.green,
                                            onChanged: (data) {
                                              setState(() {
                                                checkboxEvent = data!;
                                                print("checkboxEvent$checkboxEvent");
                                              });
                                            },
                                          ),
                                          Text(translation(context).getAllEventOfTicket, style: const TextStyle(fontWeight: FontWeight.w500)),
                                        ],
                                      ),
                                    ),
                                    value.isNotEmpty
                                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                            // InputChip(
                                            // onDeleted: () {},
                                            // onPressed: () {},
                                            // label:
                                            if (state.alertSelectMerge == false)
                                              Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                  child: RichText(
                                                      text: TextSpan(
                                                          text: '* ',
                                                          style: const TextStyle(fontWeight: FontWeight.bold, color: kredAccent),
                                                          children: <TextSpan>[
                                                        TextSpan(
                                                            text: translation(context).alertSelectMainTicket,
                                                            style: TextStyle(
                                                                fontWeight: FontWeight.bold,
                                                                color: state.alertSelectMerge == true ? kBlackColor : kRedColor))
                                                      ]))),
                                            // if (state
                                            //         .alertSelectMerge ==
                                            //     false)
                                            //   const Row(
                                            //     mainAxisSize:
                                            //         MainAxisSize.min,
                                            //     children: [
                                            //       Icon(
                                            //         size: 18,
                                            //         Icons
                                            //             .warning_rounded,
                                            //         color: kRedColor,
                                            //       ),
                                            //       Text(
                                            //           "\tXin hãy chọn 1 phiếu chính",
                                            //           style: TextStyle(
                                            //               fontWeight:
                                            //                   FontWeight
                                            //                       .bold,
                                            //               color:
                                            //                   kRedColor))
                                            //     ],
                                            //   ),
                                            // child: Text(
                                            //     "Chọn phiếu chính",
                                            //     style: TextStyle(
                                            //         fontWeight:
                                            //             FontWeight
                                            //                 .w500))),
                                            // backgroundColor: Colors.green[100],
                                            // )
                                            // ,
                                            // state.sizeTicketMerge == true
                                            //     ? const SizedBox()
                                            //     : Text('\t\t${translation(context).selectOneTicket}', style: const TextStyle(color: kredAccent)),
                                            Container(
                                              alignment: Alignment.centerLeft,
                                              child: ValueListenableBuilder(
                                                  valueListenable: selected,
                                                  builder: (context, values, child) {
                                                    return Wrap(children: [
                                                      for (var i in value)
                                                        Padding(
                                                            padding: const EdgeInsets.only(right: 8.0),
                                                            child: InputChip(
                                                                    selectedColor: kThemeApp,
                                                                    label: Text('${i.ticketId}'),
                                                                    onPressed: () {
                                                                      selected.value = i;
                                                                      _cubit.alertSelectMerge(true);
                                                                    },
                                                                    selected: values == i)
                                                                .animate(effects: [FadeEffect(duration: 300.ms)]))
                                                    ]);
                                                  }),
                                            ),
                                          ])
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                                            child: Text(translation(context).alertSelectMainTicketInList,
                                                style: const TextStyle(fontWeight: FontWeight.w500)),
                                          ),
                                    Flexible(
                                        child: (state.tickets != const Datas1.empty())
                                            ? ListView.builder(
                                                padding: EdgeInsets.zero,
                                                itemBuilder: (context, index) {
                                                  var indexes = state.tickets.data[index];
                                                  // return Text(state.tickets.data[index].title);
                                                  return ItemMerge(
                                                      data: indexes,
                                                      selected: value.contains(indexes),
                                                      onTap: () {
                                                        handleActionMerge(merges, indexes, value, state);
                                                        merges.value.length >= 2
                                                            ? _cubit.changeSizeTicketMerge(true)
                                                            : _cubit.changeSizeTicketMerge(false);
                                                      });
                                                },
                                                itemCount: state.tickets.data.length,
                                                shrinkWrap: true,
                                              )
                                            : Center(child: Text(translation(context).emptyData)))
                                  ]))))));
            });
      });
    });
  }

  handleActionMerge(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();
    String idTicket = state.ticket.ticketId.replaceAll("#", "");
    int idTickets = int.parse(idTicket);

    if (value.contains(indexs)) {
      list.remove(indexs);
      if (selected.value == indexs) {
        selected.value = const Datas2.empty();
        // _cubit.alertSelectMerge(false);
      }
      print('ID select remove ${indexs}');
    } else {
      list.add(indexs);
      _cubit.alertSelectMerge(true);
      print('ID select add ${indexs}');
    }
    dataInt.value = list;
    for (var i in list) {
      if (i.ticketId == idTickets) {
        (selected.value = i);
        _cubit.alertSelectMerge(true);
      }
    }
    print("ID list $list");
  }

  AlertDialog buildDialogMerge(List<Datas2> value, BuildContext context, TicketDetailState state) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      title: Text(translation(context).mergeTicket),
      content: Text(translation(context).alertMergeTicket),
      actions: [
        TextButton(
            child: Text(translation(context).submit),
            onPressed: () async {
              _cubit.onMergeTicket(value, checkboxContent, checkboxEvent, selected.value).then((value) {
                Navigator.of(context).pop();
                if (state.ticket.id == selected.value.id) {
                  Navigator.of(context).pop();
                  _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                } else {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                }
                FocusScope.of(context).unfocus();
              }).onError((error, stackTrace) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              });
            }),
        TextButton(
            child: Text(translation(context).cancel),
            onPressed: () {
              Navigator.of(context).pop();
            })
      ],
    );
  }
}
