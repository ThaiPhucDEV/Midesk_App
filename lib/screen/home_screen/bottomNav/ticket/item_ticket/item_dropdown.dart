import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';

import '../../../../../model/home/ticket/ticket2/tickets.dart';
import '../../../../../model/user/User.dart';
import '../../../../../utils/preference_utils.dart';

// GlobalKey ticketDropdownKey = GlobalKey();

class Item_DropDown extends StatefulWidget {
  Item_DropDown({Key? key, required this.value, required this.value2})
      : super(key: key);
  final TicketsFilter value;
  final List<dynamic> value2;

  @override
  State<Item_DropDown> createState() => _Item_DropDownState();
}

class _Item_DropDownState extends State<Item_DropDown> {
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);
  late TicketsCubit cubit;
  @override
  void initState() {
    cubit = context.read<TicketsCubit>();
    cubit.getTotalTicketcubit();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var user = User.fromJson(userMap);
    var id = user.data_user.agent_id;
    var valuess = widget.value2.map((e) => e).toList();

    return Container(
      padding: const EdgeInsets.only(top: 10.0),
      child: BlocBuilder<TicketsCubit, TicketsState>(builder: (context, state) {
        if (state.status == StateStatus.success) {
          return DropdownButtonHideUnderline(
            child: DropdownButton2<TicketsFilter>(
              iconEnabledColor: kWhiteColor,
              scrollbarRadius: const Radius.circular(40),
              scrollbarThickness: 6.0,
              buttonElevation: 2, itemHeight: 45.0,
              itemPadding:
                  const EdgeInsets.only(left: 14.0, right: 14.0, top: 8.0),
              dropdownMaxHeight: 300,
              dropdownWidth: 250,
              dropdownDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: kThemeApp,
              ),
              scrollbarAlwaysShow: true,
              alignment: AlignmentDirectional.center,
              offset: const Offset(0.0, 0.0),
              // key: ticketDropdownKey,
              iconSize: 25.0,
              value: widget.value,
              items: [
                for (int i = 0; i < TicketsFilter.values.length; i++)
                  DropdownMenuItem(
                      value: TicketsFilter.values[i],
                      child: Row(
                        children: [
                          Text(
                            TicketsFilter.values[i].name,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w500,
                                color: kWhiteColor),
                          ),
                          Text("\t" + valuess[i].values.toString(),
                              style: const TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500,
                                  color: kWhiteColor))
                        ],
                      ))
              ]
              //  TicketsFilter.values.map((TicketsFilter item) {
              //   return DropdownMenuItem<TicketsFilter>(
              //       value: item,
              //       child: Row(
              //         children: [
              //           Text(
              //             item.name,

              //             // state.dataTotal.data.first.myUnsolved.toString(),
              //             maxLines: 3,
              //             overflow: TextOverflow.ellipsis,
              //             style: const TextStyle(
              //                 fontSize: 15,
              //                 fontWeight: FontWeight.w500,
              //                 color: kWhiteColor),
              //           ),
              //           // Text(db.toString())
              //         ],
              //       ));
              // }).toList(),
              ,
              onChanged: (value) {
                if (value != null) {
                  context.read<TicketsCubit>().changeTicketFilter(value, id);
                }
              },
            ),
          );
        }
        return Text('');
      }),
    );
  }
}
