import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/diagnostics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../accessories/size/size.dart';
import '../../../../../accessories/style/HexColor.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../libs/widgets/advanced_search.dart';
import '../../../../../model/home/contacts/contacts.dart';
import '../../../../../model/home/contacts/ticket_contact.dart';
import '../../../../../utils/app_string.dart';
import '../item_ticket/item_merge.dart';

class buildMerge extends StatefulWidget {
  buildMerge({super.key, required this.id});
  String id;
  @override
  State<buildMerge> createState() => _buildMergeState();
}

class _buildMergeState extends State<buildMerge> {
  late TicketDetailCubit _cubit;
  // final ValueNotifier<List<Datas2>> merges = ValueNotifier<List<Datas2>>([]);
  // final ValueNotifier<Datas2> selected = ValueNotifier<Datas2>(const Datas2.empty());
  TextEditingController searchIdController = TextEditingController();
  TextEditingController searchNameController = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
    if (itemsRequester.isNotEmpty) {
      selectedRequester = itemsRequester.first;
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _debounce?.cancel();
  }

  bool checkboxContent = true;
  bool checkboxEvent = true;
  String selectedRequester = '';
  int closeDialog = 0;
  List<String> itemsRequester = [AppString.textRequester, "ID Ticket"];
  final _debouncer = Debouncers(milliseconds: 1000);
  DataContacts? selectedData;
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return StatefulBuilder(builder: (context, setState) {
      return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
          return Center(
              child: SizedBox(
            width: MediaQuery.of(context).size.width - 40,
            height: MediaQuery.of(context).size.height * 0.7,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15.0),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Material(
                          child: Container(
                              padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 0),
                              color: kWhiteColor,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  Expanded(
                                      child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: IconButton(
                                              icon: const Icon(Icons.keyboard_backspace_rounded),
                                              onPressed: () {
                                                Navigator.pop(context);
                                              }))),
                                  Flexible(
                                      flex: 2,
                                      child: Text("${translation(context).mergeTicket} ${state.ticket.ticketId}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontWeight: FontWeight.w500, fontSize: textMedium))),
                                  state.merges.length > 1
                                      ? Expanded(
                                          child: Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                  child: Text(translation(context).merge,
                                                      style: const TextStyle(
                                                          fontSize: 16.0,
                                                          decoration: TextDecoration.underline,
                                                          color: kBlueColor),
                                                      textAlign: TextAlign.center),
                                                  onPressed: () {
                                                    if (state.selected.id == 0) {
                                                      _cubit.alertSelectMerge(false);
                                                    } else {
                                                      if (state.merges.length >= 2) {
                                                        _cubit.changeSizeTicketMerge(true);
                                                        showDialog(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (context) {
                                                            return buildDialogMerge(state.merges, context, state);
                                                          },
                                                        ).then((value) {
                                                          // Navigator.of(context)
                                                          //     .pop();
                                                        });
                                                      } else {
                                                        _cubit.changeSizeTicketMerge(false);
                                                      }
                                                    }
                                                  }).animate(effects: [
                                                FadeEffect(duration: 1.0.seconds)
                                                // ScaleEffect(begin: Offset.zero,end:Offset(1,1),),
                                              ])))
                                      : const Expanded(child: SizedBox())
                                ]),
                                Padding(
                                    padding: const EdgeInsets.only(top: 10.0, left: 12.0),
                                    child: Row(children: [
                                      //dropdown kind search
                                      Container(
                                          margin: const EdgeInsets.symmetric(vertical: 5.0),
                                          decoration: BoxDecoration(
                                              border: Border.all(color: Colors.grey, width: 1.0),
                                              borderRadius: BorderRadius.circular(8.0)),
                                          child: DropdownButtonHideUnderline(
                                              child: DropdownButton2(
                                                  dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                                                  hint: Padding(
                                                      padding: const EdgeInsets.only(left: 0.0),
                                                      child: Text(AppString.textRequester,
                                                          style: TextStyle(fontSize: 12.0, color: Theme.of(context).hintColor))),
                                                  items: itemsRequester
                                                      .map((itemm) => DropdownMenuItem<String>(
                                                          value: itemm,
                                                          child: SizedBox(
                                                              child: Text(itemm, style: const TextStyle(fontSize: 13.0)))))
                                                      .toList(),
                                                  value: selectedRequester,
                                                  onChanged: (value) {
                                                    setState(() {
                                                      selectedRequester = value as String;
                                                    });
                                                    searchIdController.clear();
                                                    _cubit.openSearchRequester(false);
                                                  },
                                                  buttonHeight: 25.0,
                                                  itemHeight: 35.0))),
                                      //dropdown search
                                      !selectedRequester.contains('ID')
                                          ? buildSearchName(context, state)
                                          : buildSearchID(context, state)
                                    ])),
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
                                        Text(translation(context).getAllContentOfTicket,
                                            style: const TextStyle(fontWeight: FontWeight.w500)),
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
                                      Text(translation(context).getAllEventOfTicket,
                                          style: const TextStyle(fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                state.merges.isNotEmpty
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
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
                                            SizedBox(
                                              height: state.merges.length > 4 ? 90 : 40,
                                              child: Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  const SizedBox(width: 10.0),
                                                  Expanded(
                                                      child: SingleChildScrollView(
                                                    child: Container(
                                                        alignment: Alignment.centerLeft,
                                                        child: Wrap(children: [
                                                          for (var i in state.merges)
                                                            Padding(
                                                                padding: const EdgeInsets.only(right: 8.0),
                                                                child: InputChip(
                                                                        padding: EdgeInsets.zero,
                                                                        selectedColor: kThemeApp,
                                                                        label: Text('${i.ticketId}',
                                                                            style: const TextStyle(fontSize: 12.0)),
                                                                        onPressed: () {
                                                                          _cubit.changeItemMainTicket(i);
                                                                          _cubit.alertSelectMerge(true);
                                                                        },
                                                                        selected: state.selected == i)
                                                                    .animate(effects: [FadeEffect(duration: 300.ms)]))
                                                        ])),
                                                  )),
                                                  IconButton(
                                                    icon: const Icon(FontAwesomeIcons.trash, color: Colors.black54, size: 18.0),
                                                    onPressed: () {
                                                      _cubit.resetMerge();
                                                    },
                                                  )
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 10.0)
                                          ])
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                                        child: Text(translation(context).alertSelectMainTicketInList,
                                            style: const TextStyle(fontWeight: FontWeight.w500)),
                                      ),
                              ]))),
                      Expanded(
                          child: (state.tickets != const Datas1.empty())
                              ? Material(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: state.tickets.data.isEmpty
                                        ? EmptyData(
                                            height: 60.0, width: 60.0, changeTitle: translation(context).alertSearchIdOrRequester)
                                        : ListView.builder(
                                            padding: EdgeInsets.zero,
                                            itemBuilder: (context, index) {
                                              var indexes = state.tickets.data[index];
                                              // return Text(state.tickets.data[index].title);
                                              return ItemMerge(
                                                  data: indexes,
                                                  selected: state.merges.any((e) => e.id == indexes.id),
                                                  onTap: () {
                                                    _cubit.handleActionMerge(indexes);
                                                    state.merges.length >= 2
                                                        ? _cubit.changeSizeTicketMerge(true)
                                                        : _cubit.changeSizeTicketMerge(false);
                                                  });
                                            },
                                            itemCount: state.tickets.data.length,
                                            shrinkWrap: true,
                                          ),
                                  ),
                                )
                              : Center(child: Material(color: kWhiteColor, child: EmptyData(height: 60.0, width: 60.0))))
                    ],
                  ),
                  if (state.isOpenSearch)
                    Positioned(
                        top: 102.0,
                        right: 10.0,
                        child: Material(
                          child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade300, borderRadius: const BorderRadius.all(Radius.circular(12.0))),
                              height: 250,
                              width: size.width * 0.5,
                              child:
                                  Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  Expanded(
                                      child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(translation(context).listResult,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)))),
                                  const SizedBox(width: 10.0),
                                  IconButton(
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.close),
                                      onPressed: () {
                                        _cubit.openSearchRequester(false);
                                      },
                                      color: kredAccent)
                                ]),
                                Expanded(
                                    child: ListView(padding: const EdgeInsets.symmetric(horizontal: 10), children: [
                                  if (state.contacts.data.isNotEmpty)
                                    for (var i in state.contacts.data)
                                      InkWell(
                                          child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              decoration:
                                                  const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(12))),
                                              child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    Container(
                                                        decoration: BoxDecoration(
                                                            color: Colors.white, borderRadius: BorderRadius.circular(15.0)),
                                                        margin: const EdgeInsets.only(right: 8),
                                                        height: 30,
                                                        width: 30,
                                                        child: const Icon(Icons.person)),
                                                    Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          SizedBox(
                                                              width: size.width * 0.31,
                                                              child: Text(i.fullname,
                                                                  style: const TextStyle(color: Colors.black, fontSize: 12))),
                                                          SizedBox(
                                                              width: size.width * 0.31,
                                                              child: Text(i.email != "" ? i.email : "No email",
                                                                  style: const TextStyle(color: Colors.black, fontSize: 12)))
                                                        ])
                                                  ])),
                                          onTap: () {
                                            setState(() => selectedData = i);
                                            searchNameController.text = selectedData?.fullname ?? "";
                                            searchNameController.selection =
                                                TextSelection.collapsed(offset: searchNameController.text.length);
                                            _cubit.searchMergeTicket(requester: i.id.toString());
                                            _cubit.openSearchRequester(!state.isOpenSearch);
                                            // Navigator.of(context).pop();
                                          }),
                                  if (state.contacts.data.isEmpty)
                                    Padding(padding: const EdgeInsets.only(top: 28.0), child: EmptyData(height: 60, width: 60))
                                ])),
                                const SizedBox(height: 10.0)
                              ])),
                        ))
                ],
              ),
            ),
          ));
        },
      );
    });
  }

  Container buildSearchID(BuildContext context, TicketDetailState state) {
    return Container(
      padding: const EdgeInsets.only(left: 8.0),
      height: 27.0,
      width: MediaQuery.of(context).size.width * 0.43,
      child: TextFormField(
        cursorHeight: 15.0,
        onChanged: onTextChangeIdMerge,
        controller: searchIdController,
        onFieldSubmitted: (value) {
          _cubit.searchMergeTicket(id: searchIdController.text);
        },
        decoration: InputDecoration(
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
            isDense: true,
            contentPadding: const EdgeInsets.only(left: 8.0),
            hintText: "${translation(context).search} ID Ticket",
            hintStyle: const TextStyle(color: kCFCFCF, fontSize: 13.0),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                searchIdController.text.isEmpty
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.search),
                        onPressed: () {},
                      )
                    : IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchIdController.clear();
                          // _cubit.searchMergeTicket(reset: true);
                          _cubit.getTicketContact(state.ticket.requester);
                        },
                      ),
              ],
            )),
      ),
    );
  }

  Container buildSearchName(BuildContext context, TicketDetailState state) {
    return Container(
        height: 27.0,
        padding: const EdgeInsets.only(left: 8.0),
        width: MediaQuery.of(context).size.width * 0.43,
        child: TextFormField(
          controller: searchNameController,
          onTap: () {
            _cubit.openSearchRequester(!state.isOpenSearch);
          },
          onChanged: onTextChangeNameMerge,
          // onSaved: (value) => _cubit.searchContactsCubit(data: searchIdController.text),
          onFieldSubmitted: (value) {
            _cubit.openSearchRequester(true);
            _cubit.searchContactsCubit(data: searchNameController.text);
          },
          cursorHeight: 15.0,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.only(left: 8.0),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
            suffixIcon: IconButton(
                padding: EdgeInsets.zero,
                icon: searchNameController.text.isEmpty ? const Icon(Icons.search) : const Icon(Icons.clear, color: kredAccent),
                onPressed: () {
                  searchNameController.clear();
                  // _cubit.searchContactsCubit(data: searchNameController.text);
                  _cubit.searchMergeTicket(reset: true);
                }),
            hintText: translation(context).searchByName,
            hintStyle: const TextStyle(color: kCFCFCF, fontSize: 13.0),
            // border: OutlineInputBorder(borderSide: BorderSide(width: 1.0, color: kredAccent)),
            isDense: true,
          ),
        ));
  }

  void onTextChangeNameMerge(String text) {
    _debouncer.run(() {
      if (text.isEmpty) {
        _cubit.openSearchRequester(false);
        _cubit.searchMergeTicket(reset: true);
      } else {
        _cubit.openSearchRequester(true);
        _cubit.searchContactsCubit(data: searchNameController.text);
      }
    });
  }

  void onTextChangeIdMerge(String data) {
    _debouncer.run(() {
      if (data.isEmpty) {
        _cubit.searchMergeTicket(reset: true);
      } else {
        _cubit.searchMergeTicket(id: searchIdController.text);
      }
    });
  }

  Timer? _debounce;
  _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      // (query.isEmpty) ? _cubit.fetchRequester() : _cubit.searchContactsCubit(data: query);
      // do something with query
      if (query.isEmpty) {
        _cubit.openSearchRequester(false);
        _cubit.searchMergeTicket(reset: true);
      } else {
        _cubit.openSearchRequester(true);
        _cubit.searchContactsCubit(data: searchNameController.text);
      }
    });
  }

  AlertDialog buildDialogMerge(List<Datas2> value, BuildContext context, TicketDetailState state) {
    return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        title: Row(children: [
          Image.asset('assets/images/merge.png', width: 14.0, height: 14.0),
          const SizedBox(width: 8.0),
          Text(translation(context).mergeTicket, style: const TextStyle(fontSize: 16.0))
        ]),
        content: Text(translation(context).alertMergeTicket, style: const TextStyle(fontSize: 14.0)),
        actions: [
          TextButton(
              child: Text(translation(context).submit),
              onPressed: () async {
                _cubit.onMergeTicket(value, checkboxContent, checkboxEvent, state.selected).then((value) {
                  Navigator.of(context).pop();
                  if (state.ticket.id == state.selected.id) {
                    Navigator.of(context).pop();
                    _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                  } else {
                    Navigator.of(context).popUntil((_) => closeDialog++ >= 2);
                    // Navigator.of(context).pop();
                    // Navigator.of(context).pop();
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
        ]);
  }
}
