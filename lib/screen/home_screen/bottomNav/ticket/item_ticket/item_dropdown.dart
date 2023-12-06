import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../../../../main.dart';
import '../../../../../model/user/User.dart';
import '../../../../../utils/preference_utils.dart';

// GlobalKey ticketDropdownKey = GlobalKey();

class ItemDropDown extends StatefulWidget {
  ItemDropDown(
      {Key? key,
      required this.value,
      required this.value2,
      required this.onChangeCallback})
      : super(key: key);
  final TicketsFilter value;
  final Function onChangeCallback;
  final List<dynamic> value2;

  @override
  State<ItemDropDown> createState() => _ItemDropDownState();
}

class _ItemDropDownState extends State<ItemDropDown> {
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  late TicketsCubit cubit;
  @override
  void initState() {
    // cubit = context.read<TicketsCubit>();
    // TODO: implement initState
    super.initState();
  }

  bool? size;
  @override
  Widget build(BuildContext context) {
    size = MediaQuery.of(context).size.width <= 385 ? true : false;
    var user = User.fromJson(userMap);
    var id = user.data_user.agent_id;
    var valuess = widget.value2.map((e) => e).toList();

    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) {
        return state.hideTime == true
            ? Text(translation(context).filter,
                style: TextStyle(fontSize: 18.0))
            : DropdownButtonHideUnderline(
                child: DropdownButton2<TicketsFilter>(
                  // isExpanded: true,
                  // icon: const Visibility(
                  //     visible: true, child: Icon(Icons.keyboard_arrow_down)),
                  iconEnabledColor: kWhiteColor,
                  scrollbarRadius: const Radius.circular(40),
                  scrollbarThickness: 6.0,
                  buttonElevation: 2, itemHeight: 45.0,
                  itemPadding:
                      const EdgeInsets.only(left: 14.0, right: 14.0, top: 8.0),
                  dropdownMaxHeight: null,
                  // dropdownWidth: MediaQuery.of(context).size.width * 0.8,
                  dropdownDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: kThemeApp,
                  ),
                  scrollbarAlwaysShow: true,
                  alignment: AlignmentDirectional.center,
                  offset: const Offset(10.0, 0.0),
                  // key: ticketDropdownKey,
                  iconSize: 25.0,
                  value: widget.value,
                  items: [
                    for (int i = 0; i < TicketsFilter.values.length; i++)
                      DropdownMenuItem(
                          value: TicketsFilter.values[i],
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                    getFilterName(TicketsFilter.values[i].name),
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: size ?? false ? 12.0 : 16.0,
                                        fontWeight: FontWeight.w500,
                                        color: kWhiteColor)),
                                valuess.isEmpty
                                    ? const Text("\t\t\t\t\t\t")
                                    //number ticket
                                    : Text("\t${valuess[i].values}",
                                        style: TextStyle(
                                            fontSize:
                                                size ?? false ? 10.0 : 12.0,
                                            fontWeight: FontWeight.w500,
                                            color: kWhiteColor)),
                              ]))
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      // context.read<TicketsCubit>().changeTicketFilter(value, id);
                      // setState(() {
                      TicketsCubit.valueFilterSelected = value;
                      widget.onChangeCallback();
                      BlocProvider.of<TicketsCubit>(context).hideTime(false);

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
