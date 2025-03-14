import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';

// GlobalKey ticketDropdownKey = GlobalKey();

class ItemDropDown extends StatefulWidget {
  const ItemDropDown({Key? key, required this.value, required this.valueTotal, required this.onChangeCallback}) : super(key: key);
  final TicketsFilter value;
  final Function onChangeCallback;
  final List<dynamic> valueTotal;

  @override
  State<ItemDropDown> createState() => _ItemDropDownState();
}

class _ItemDropDownState extends State<ItemDropDown> {
  bool size = false;
  late TicketsCubit cubit;

  @override
  void initState() {
    // cubit = context.read<TicketsCubit>();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size.width <= 385 ? true : false;
    TicketsCubit.totalAll = widget.valueTotal.map((e) => e).toList();

    if (TicketsCubit.currentTotal == '' && TicketsCubit.totalAll.isNotEmpty) {
      TicketsCubit.currentTotal = TicketsCubit.totalAll.first.values.toString();
    }

    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        return state.hideTime == true
            ? Text(translation(context).filter, style: const TextStyle(fontSize: 18.0))
            : DropdownButtonHideUnderline(
                child: DropdownButton2<TicketsFilter>(
                  customButton: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const IconButton(padding: EdgeInsets.zero, icon: Icon(null), onPressed: null),
                      Flexible(
                        child: Text(
                          '${getFilterName(TicketsCubit.valueFilterSelected.name)} ${TicketsCubit.currentTotal}',
                          style: const TextStyle(color: kWhiteColor, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down)
                    ],
                  ),
                  // isExpanded: true,
                  // icon: const Visibility(
                  //     visible: true, child: Icon(Icons.keyboard_arrow_down)),
                  // iconEnabledColor: kWhiteColor,
                  // scrollbarRadius: const Radius.circular(40),
                  // scrollbarThickness: 6.0, isDense: true,
                  // buttonElevation: 2, itemHeight: 45.0,
                  // itemPadding: const EdgeInsets.only(left: 10.0, right: 14.0, top: 8.0),
                  // dropdownMaxHeight: null,
                  // dropdownWidth: MediaQuery.of(context).size.width * 0.75,
                  // dropdownDecoration: BoxDecoration(
                  //   borderRadius: BorderRadius.circular(10),
                  //   color: kThemeApp,
                  // ),
                  // scrollbarAlwaysShow: true,
                  // offset: Offset(35, 10.0),
                  // key: ticketDropdownKey,
                  // iconSize: 25.0,
                  isExpanded: true,
                  iconStyleData: IconStyleData(
                    icon: const Visibility(visible: true, child: Icon(Icons.keyboard_arrow_down)),
                  ),
                  buttonStyleData: ButtonStyleData(
                      decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: kThemeApp,
                  )),
                  dropdownStyleData: DropdownStyleData(
                      offset: Offset(25, 10.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: kThemeApp,
                      )),
                  value: widget.value,
                  alignment: AlignmentDirectional.center,
                  items: [
                    for (int i = 0; i < TicketsFilter.values.length; i++)
                      DropdownMenuItem(
                          value: TicketsFilter.values[i],
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(getFilterName(TicketsFilter.values[i].name),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: size ? 13.0 : 15.0, fontWeight: FontWeight.w500, color: kWhiteColor)),
                            TicketsCubit.totalAll.isEmpty
                                ? const Text("\t\t\t\t\t\t")
                                //number ticket
                                : Text("\t${TicketsCubit.totalAll[i].values}",
                                    style: TextStyle(fontSize: size ? 13.0 : 13.0, fontWeight: FontWeight.w500, color: kWhiteColor))
                          ]))
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      // context.read<TicketsCubit>().changeTicketFilter(value, id);
                      // setState(() {
                      TicketsCubit.valueFilterSelected = value;
                      for (var item = 0; item < TicketsFilter.values.length; item++) {
                        if (TicketsFilter.values[item] == value) {
                          TicketsCubit.currentTotal = "${TicketsCubit.totalAll[item].values}";
                        }
                      }
                      widget.onChangeCallback();
                      BlocProvider.of<TicketsCubit>(context).isHideTime(false);
                      // context.read<TicketsCubit>().state.filter = value;
                      // context.read<TicketsCubit>().fetchTickets(
                      //     refresh: true,
                      //     filter: value,
                      //     id: id,
                      //     time: context.read<TicketsCubit>().time);
                      // });
                    }
                  },
                ),
              );
      },
    );
  }

  String getFilterName(String name) {
    switch (name) {
      case "My unsolved tickets":
        return translation(context).yourUnsolvedTickets;
      case 'Unsolved tickets in team':
        return translation(context).unsolvedTicketTeam;
      case "Closed tickets":
        return translation(context).closedTickets;
      case 'My created tickets':
        return translation(context).createdTickets;
      case 'Pending tickets':
        return translation(context).pendingTickets;
      case 'My followed tickets':
        return translation(context).followedTickets;
      case 'Deleted tickets':
        return translation(context).deletedTickets;
      case 'Unassigned tickets':
        return translation(context).unassignedTickets;
      case 'Solved tickets':
        return translation(context).solvedTickets;
      // ... Thêm các trường hợp khác ở đây ...
      default:
        return '';
    }
  }
}
