import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../accessories/size/size.dart';
import '../../../../../accessories/style/HexColor.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../libs/widgets/widget_emptydata.dart';
import '../../../../../model/home/contacts/contacts.dart';
import '../../../../../model/home/contacts/ticket_contact.dart';
import '../../../../../utils/app_string.dart';
import '../item_ticket/item_merge.dart';

class buildLink extends StatefulWidget {
  buildLink({required this.id, super.key});
  String id;

  @override
  State<buildLink> createState() => _buildLinkState();
}

class _buildLinkState extends State<buildLink> {
  late TicketDetailCubit _cubit;
  final ValueNotifier<List<Datas2>> links = ValueNotifier<List<Datas2>>([]);
  final ValueNotifier<Datas2> selectedLink = ValueNotifier<Datas2>(const Datas2.empty());
  TextEditingController searchIdController = TextEditingController();
  TextEditingController searchNameController = TextEditingController();

  String selectedRequester = 'Requester';
  List<String> itemsRequester = [AppString.textRequester, "ID Ticket"];
  Timer? _debounce;
  _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      (query.isEmpty) ? _cubit.fetchRequester() : _cubit.searchContactsCubit(data: query);
      // do something with query
    });
  }

  final _debouncer = Debouncers(milliseconds: 1000);
  void onTextChangeNameLink(String text) {
    _debouncer.run(() {
      if (text.isEmpty) {
        _cubit.searchMergeTicket(reset: true, isLink: true);
      } else {
        _cubit.openSearchRequester(true);
        _cubit.searchContactsCubit(data: searchNameController.text);
      }
    });
  }

  void onTextChangeIdLink(String data) {
    _debouncer.run(() {
      if (data.isEmpty) {
        _cubit.searchMergeTicket(reset: true, isLink: true);
      } else {
        _cubit.searchMergeTicket(id: searchIdController.text, isLink: true);
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
  }

  DataContacts? searchRequester(BuildContext context, StateSetter setState) {
    Size size = MediaQuery.of(context).size;
    showDialog(
        context: context,
        builder: (context) => BlocProvider.value(
            value: _cubit,
            child: Dialog(
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(32.0))),
                child: BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
                  return Container(
                      padding: const EdgeInsets.all(10.0),
                      height: 400,
                      child: Column(children: [
                        Container(
                            margin: const EdgeInsets.only(top: 10.0),
                            height: 20,
                            child: Text(
                                style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                                "${translation(context).search.toUpperCase()}\t${translation(context).requester.toUpperCase()}")),
                        Container(
                          height: 70.0,
                          padding: const EdgeInsets.only(left: 20.0, right: 20, top: 20.0),
                          child: TextFormField(
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                                hintText:
                                    '${translation(context).searchByName}\t,${translation(context).phone.toLowerCase()},email,...',
                                hintStyle: const TextStyle(fontSize: 12.0),
                                isDense: true,
                                // enabledBorder: OutlineInputBorder(borderSide: BorderSide(width: 1.0, color: Colors.blue)),
                                border: const OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                                ),
                                suffixIcon: IconButton(
                                  icon: state.contacts.data.isNotEmpty ? const Icon(Icons.search) : const Icon(Icons.clear),
                                  onPressed: () {
                                    if (state.contacts.data.isNotEmpty) {
                                      _cubit.searchContactsCubit(data: searchIdController.text);
                                    } else {
                                      _cubit.fetchRequester();
                                      searchIdController.clear();
                                    }
                                  },
                                )),
                            controller: searchIdController,
                            onFieldSubmitted: (value) {
                              // selectedData = DataContacts.empty();
                              _cubit.searchContactsCubit(data: searchIdController.text);
                            },
                          ),
                        ),
                        const Divider(
                          color: Colors.black,
                          thickness: 1.0,
                          endIndent: 20.0,
                          indent: 20.0,
                        ),
                        Expanded(
                            child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListView(children: [
                            if (state.contacts.data.isNotEmpty)
                              for (var i in state.contacts.data)
                                Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: InkWell(
                                        child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(12))),
                                            child: Row(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Container(
                                                      decoration: BoxDecoration(
                                                          color: Colors.grey[350], borderRadius: BorderRadius.circular(15.0)),
                                                      margin: const EdgeInsets.only(right: 8),
                                                      height: 30,
                                                      width: 30,
                                                      child: const Icon(Icons.person)),
                                                  const SizedBox(width: 8.0),
                                                  Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        SizedBox(
                                                            width: size.width * 0.5,
                                                            child: Text(i.fullname,
                                                                style: const TextStyle(color: Colors.black, fontSize: 12))),
                                                        const SizedBox(width: 4.0),
                                                        SizedBox(
                                                            width: size.width * 0.5,
                                                            child: Text(i.email != "" ? i.email : "No email",
                                                                style: const TextStyle(color: Colors.black, fontSize: 12)))
                                                      ])
                                                ])),
                                        onTap: () {
                                          setState(() => selectedData = i);
                                          _cubit.searchMergeTicket(requester: i.id.toString(), isLink: true);
                                          Navigator.of(context).pop();
                                        })),
                            if (!state.contacts.data.isNotEmpty)
                              Padding(padding: const EdgeInsets.only(top: 40), child: EmptyData(height: 60.0, width: 60.0))
                          ]),
                        )),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(translation(context).cancel),
                            ),
                          ],
                        )
                      ]));
                }))));
    return selectedData;
  }

  DataContacts? selectedData;
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Center(child: BlocBuilder<TicketDetailCubit, TicketDetailState>(builder: (context, state) {
      return Container(
          margin: const EdgeInsets.only(top: 10),
          width: MediaQuery.of(context).size.width - 40,
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(15.0)), color: kBackGroundParentChild),
          child: DefaultTextStyle(
              style: const TextStyle(),
              child: Material(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  ),
                  child: ValueListenableBuilder(
                      valueListenable: links,
                      builder: (context, value, child) {
                        return Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Stack(children: [
                              Column(children: [
                                const SizedBox(
                                  height: 10,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Expanded(
                                        child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: const Icon(
                                                  Icons.keyboard_backspace_rounded,
                                                  color: Colors.black,
                                                )))),
                                    Expanded(
                                      flex: 2,
                                      child: Text("${translation(context).linkTicket} ${state.ticket.ticketId}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontWeight: FontWeight.w500, fontSize: textMedium)),
                                    ),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                            onPressed: () {
                                              if (links.value.isNotEmpty) {
                                                showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (context) {
                                                    return AlertDialog(
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                                      title: Text(translation(context).linkTicket),
                                                      content: Text(translation(context).alertLinkTicket),
                                                      actions: [
                                                        TextButton(
                                                            child: Text(translation(context).cancel),
                                                            onPressed: () {
                                                              Navigator.of(context).pop();
                                                            }),
                                                        TextButton(
                                                            child: Text(translation(context).submit),
                                                            onPressed: () async {
                                                              if (links.value.isNotEmpty) {
                                                                _cubit.onLinkTicket(value, state.ticket.id);
                                                                Navigator.of(context).pop();
                                                              }
                                                              _cubit.fetchTicket(refresh: false, id: widget.id.toString());
                                                              Navigator.of(context).pop();
                                                            }),
                                                      ],
                                                    );
                                                  },
                                                ).then((value) {
// _cubit.alertSelectMerge(false);
// Navigator.of(context)
//     .pop();
                                                });
                                              }
                                            },
                                            child: links.value.isNotEmpty
                                                ? const Text("Link",
                                                        style: TextStyle(
                                                            fontSize: 16.0,
                                                            decoration: TextDecoration.underline,
                                                            color: kBlueColor))
                                                    .animate(effects: [FadeEffect(duration: 1.0.seconds)])
                                                : const Text('')),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                    padding: const EdgeInsets.only(top: 10.0, left: 18.0),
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
                                                      padding: const EdgeInsets.all(10.0),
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
                                                      selectedRequester = value!;
                                                    });
                                                    searchIdController.clear();
                                                    _cubit.openSearchRequester(false);
                                                  },
                                                  buttonHeight: 25.0,
                                                  itemHeight: 35.0))),
                                      //dropdown search
                                      !selectedRequester.contains('ID')
                                          ? buildSearchRequester(context, state)
                                          : buildSearchID(context, state)
                                    ])),
                                const Divider(indent: 20, endIndent: 20, color: Colors.black),
// Row(mainAxisSize: MainAxisSize.min, children: [
//   Container(
//     width: 140.0,
//     height: 30,
//     margin: const EdgeInsets.symmetric(vertical: 5.0),
//     decoration:
//         BoxDecoration(border: Border.all(color: kBlackColor, width: 0.5), borderRadius: BorderRadius.circular(12.0)),
//     child: DropdownButtonHideUnderline(
//         child: DropdownButton2(
//       hint: Padding(
//           padding: const EdgeInsets.only(left: 5.0),
//           child: Text(AppString.textRequester, style: TextStyle(fontSize: 12.0, color: Theme.of(context).hintColor))),
//       items: itemsRequester
//           .map((itemm) => DropdownMenuItem<String>(
//               value: itemm,
//               child: SizedBox(
//                   width: MediaQuery.of(context).size.width * 0.15,
//                   child: Text(itemm, style: const TextStyle(fontSize: 13.0)))))
//           .toList(),
//       value: selectedValue,
//       onChanged: (value) {
//         setState(() {
//           selectedValue = value as String;
//         });
//       },
//       buttonHeight: 25.0,
//       itemHeight: 35.0,
//     )),
//   ),
//   Container(
//       width: 180.0,
//       height: 30,
//       margin: const EdgeInsets.only(bottom: 5.0, top: 5.0, left: 5.0),
//       child: TextFormField(
//           decoration: InputDecoration(
//               hintText: "search...",
//               border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
//               contentPadding: const EdgeInsets.only(left: 8.0))))
// ]),
                                Container(
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.only(left: 14.0),
                                  child: ValueListenableBuilder(
                                      valueListenable: selectedLink,
                                      builder: (context, values, child) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            (links.value.isEmpty)
                                                ? Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Icon(size: 18, Icons.warning_rounded, color: kRedColor),
                                                      Padding(
                                                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                        child: Text("\t${translation(context).alertSelectTicket}",
                                                            style:
                                                                const TextStyle(fontWeight: FontWeight.bold, color: kRedColor)),
                                                      )
                                                    ],
                                                  )
                                                : Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                                    child: Text("\t${translation(context).links} :",
                                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                                  ),
                                            Wrap(children: [
                                              for (var i in value)
                                                Padding(
                                                    padding: const EdgeInsets.only(right: 8.0),
                                                    child: InputChip(
                                                      selectedColor: kThemeApp,
                                                      label: Text(i.ticketId.toString()),
                                                      onPressed: () {
                                                        onTapInputLink(links, i, value, state);
                                                      },
                                                    ))
                                            ]),
                                          ],
                                        );
                                      }),
                                ),
                                Flexible(
                                    child: state.tickets != const Datas1.empty()
                                        ? ListView.builder(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            itemBuilder: (context, index) {
                                              var item = state.dataLinks[index];
                                              return Container(
                                                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                                                  child: ItemMerge(
                                                      data: item,
                                                      selected: value.any((e) => e.id == item.id),
                                                      //     selected: state.merges.any((e) => e.id == indexes.id),
                                                      onTap: () => handleActionLink(links, item, value, state)));
                                            },
                                            itemCount: state.dataLinks.length,
                                          )
                                        : Center(
                                            child: EmptyData(
                                            height: 60.0,
                                            width: 60.0,
                                          ))),
                                const SizedBox(height: 20.0)
                              ]),
                              if (state.isOpenSearch)
                                Positioned(
                                    top: 100.0,
                                    right: 0,
                                    child: Container(
                                        decoration: BoxDecoration(
                                            color: Colors.grey.shade300,
                                            borderRadius: const BorderRadius.all(Radius.circular(12.0))),
                                        height: 250,
                                        width: size.width * 0.5,
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  const SizedBox(width: 40.0),
                                                  Text(translation(context).listResult,
                                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                                  IconButton(
                                                    icon: const Icon(Icons.close),
                                                    onPressed: () {
                                                      _cubit.openSearchRequester(false);
                                                    },
                                                    color: kredAccent,
                                                  ),
                                                ],
                                              ),
                                              Expanded(
                                                  child:
                                                      ListView(padding: const EdgeInsets.symmetric(horizontal: 10.0), children: [
                                                if (state.contacts.data.isNotEmpty)
                                                  for (var i in state.contacts.data)
                                                    Padding(
                                                        padding: const EdgeInsets.only(top: 0.0),
                                                        child: InkWell(
                                                            child: Container(
                                                                padding: const EdgeInsets.symmetric(vertical: 8),
                                                                decoration: const BoxDecoration(
                                                                    borderRadius: BorderRadius.all(Radius.circular(12))),
                                                                child: Row(
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                      Container(
                                                                          decoration: BoxDecoration(
                                                                              color: kWhiteColor,
                                                                              borderRadius: BorderRadius.circular(15.0)),
                                                                          margin: const EdgeInsets.only(right: 8),
                                                                          height: 30,
                                                                          width: 30,
                                                                          child: const Icon(Icons.person)),
                                                                      Column(
                                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                                          children: [
                                                                            SizedBox(
                                                                                width: size.width * 0.35,
                                                                                child: Text(i.fullname,
                                                                                    style: const TextStyle(
                                                                                        color: Colors.black, fontSize: 12))),
                                                                            SizedBox(
                                                                                width: size.width * 0.35,
                                                                                child: Text(i.email != "" ? i.email : "No email",
                                                                                    style: const TextStyle(
                                                                                        color: Colors.black, fontSize: 12)))
                                                                          ])
                                                                    ])),
                                                            onTap: () {
                                                              setState(() => selectedData = i);
                                                              searchNameController.text = selectedData?.fullname ?? "";
                                                              searchNameController.selection = TextSelection.collapsed(
                                                                  offset: searchNameController.text.length);
                                                              _cubit.openSearchRequester(!state.isOpenSearch);
                                                              _cubit.searchMergeTicket(requester: i.id.toString(), isLink: true);
                                                            })),
                                                if (state.contacts.data.isEmpty)
                                                  Padding(
                                                      padding: const EdgeInsets.only(top: 28.0),
                                                      child: EmptyData(height: 60, width: 60))
                                              ])),
                                              const SizedBox(height: 10.0)
                                            ])))
                            ]));
                      }))));
    }));
  }

  Container buildSearchID(BuildContext context, TicketDetailState state) {
    return Container(
        height: 27.0,
        padding: const EdgeInsets.only(left: 8.0),
        width: MediaQuery.of(context).size.width * 0.43,
        child: TextFormField(
            cursorHeight: 15.0,
            onChanged: onTextChangeIdLink,
            controller: searchIdController,
            onFieldSubmitted: (value) {
              _cubit.searchMergeTicket(id: searchIdController.text, isLink: true);
            },
            decoration: InputDecoration(
                contentPadding: const EdgeInsets.only(left: 8.0),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0), borderSide: const BorderSide(color: Colors.grey, width: 1.0)),
                isDense: true,
                hintText: "${translation(context).search} ID Ticket",
                hintStyle: const TextStyle(color: kCFCFCF, fontSize: 13.0),
                suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchIdController.clear();
                        _cubit.searchMergeTicket(id: searchIdController.text, isLink: true, reset: true);
                      })
                ]))));
  }

  Container buildSearchRequester(BuildContext context, TicketDetailState state) {
    return Container(
      height: 27,
      padding: const EdgeInsets.only(left: 8.0),
      width: MediaQuery.of(context).size.width * 0.43,
      child: TextFormField(
          controller: searchNameController,
          onTap: () {
            _cubit.openSearchRequester(!state.isOpenSearch);
          },
          onChanged: onTextChangeNameLink,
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
                icon: searchNameController.text.isEmpty ? const Icon(Icons.search) : const Icon(Icons.clear),
                onPressed: () {
                  searchNameController.clear();
                  _cubit.searchMergeTicket(reset: true, isLink: true);
                  // _cubit.searchContactsCubit(data: searchNameController.text);
                  // if (state.isOpenSearch == false) {
                  //   _cubit.openSearchRequester(!state.isOpenSearch);
                  // }
                }),
            hintText: translation(context).searchByName,
            hintStyle: const TextStyle(color: kCFCFCF, fontSize: 13.0),
            // border: OutlineInputBorder(borderSide: BorderSide(width: 1.0, color: kredAccent)),
            isDense: true,
          )),
    );
  }

  handleActionLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();

    if (list.isEmpty || !list.any((element) => element.id == indexs.id)) {
      list.add(indexs);
      print('ID select add ${state.selected}');
      _cubit.alertSelectMerge(true);
      // emit(state.copyWith(merges: list));
    } else {
      list.removeWhere((element) => element.id == indexs.id);
      if (state.selected == indexs) {
        state.selected = const Datas2.empty();
        _cubit.alertSelectMerge(false);
        print('ID select remove ${state.selected}');
      }
      // emit(state.copyWith(merges: list));
    }
    // if (value.contains(indexs)) {
    //   list.remove(indexs);
    //   if (selectedLink.value == indexs) {
    //     selectedLink.value = const Datas2.empty();
    //     // _cubit.alertSelectMerge(false);
    //   }
    //   print('ID select remove ${indexs}');
    // } else {
    //   list.add(indexs); //selected.value=indexs;
    //   selectedLink.value = indexs;
    //   _cubit.alertSelectMerge(true);
    //   print('ID select add ${indexs}');
    // }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
    print("ID list $list");
  }

  onTapInputLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();
    if (value.any((element) => element.id == indexs.id)) {
      list.remove(indexs);
      print('ID select remove ${indexs}');
    }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
  }
}
