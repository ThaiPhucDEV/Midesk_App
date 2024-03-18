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
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _cubit = context.read<TicketDetailCubit>();
  }

  @override
  Widget build(BuildContext context) {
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
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Expanded(
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextButton(onPressed: () {}, child: Icon(Icons.arrow_back)))),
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
                                                        fontSize: 16.0, decoration: TextDecoration.underline, color: kBlueColor))
                                                .animate(effects: [FadeEffect(duration: 1.0.seconds)])
                                            : Text('')),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                              indent: 20,
                              endIndent: 20,
                              color: Colors.black,
                            ),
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
                                                        style: const TextStyle(fontWeight: FontWeight.bold, color: kRedColor)),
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
// merges.value.remove(i);
// selected.value = i;
                                                    onTapInputLink(links, i, value, state);
                                                  },
                                                ))
                                        ]),
                                      ],
                                    );
                                  }),
                            ),
                            Flexible(
                                child: (state.dataLinks.isNotEmpty)
                                    ? ListView.builder(
                                        padding: EdgeInsets.zero,
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          var item = state.dataLinks[index];
                                          return Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 16.0),
                                              child: ItemMerge(
                                                  data: item,
                                                  selected: value.contains(item),
                                                  onTap: () => handleActionLink(links, item, value, state)));
                                        },
                                        itemCount: state.dataLinks.length,
                                      )
                                    : Center(child: Text(translation(context).emptyData))),
                            const SizedBox(height: 20.0)
                          ]));
                    }))),
      );
    }));
  }

  handleActionLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();

    if (value.contains(indexs)) {
      list.remove(indexs);
      if (selectedLink.value == indexs) {
        selectedLink.value = const Datas2.empty();
        // _cubit.alertSelectMerge(false);
      }
      print('ID select remove ${indexs}');
    } else {
      list.add(indexs); //selected.value=indexs;
      selectedLink.value = indexs;
      _cubit.alertSelectMerge(true);
      print('ID select add ${indexs}');
    }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
    print("ID list $list");
  }

  onTapInputLink(ValueNotifier<List<Datas2>> dataInt, Datas2 indexs, List<Datas2> value, TicketDetailState state) {
    var list = dataInt.value.toList();
    if (value.contains(indexs)) {
      list.remove(indexs);
      print('ID select remove ${indexs}');
    }
    if (list.isEmpty) {
      _cubit.alertSelectMerge(false);
    }
    dataInt.value = list;
  }
}
