import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';

// GlobalKey ticketDropdownKey = GlobalKey();

class Item_DropDown extends StatefulWidget {
  const Item_DropDown({
    Key? key,
    required this.value,
  }) : super(key: key);
  final TicketsFilter value;

  @override
  State<Item_DropDown> createState() => _Item_DropDownState();
}

// <String>[
//               'Unassigned tickets',
//               'All unsolved tickets(3)',
//               'Pending tickets(2)',
//               'Recently solved tickets',
//               'All Ticket',
//               'Your unsolved tickets'
//             ]

class _Item_DropDownState extends State<Item_DropDown> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 10.0),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<TicketsFilter>(
          dropdownElevation: 3,
          scrollbarRadius: const Radius.circular(40),
          scrollbarThickness: 6.0,
          buttonElevation: 2, itemHeight: 45.0,
          itemPadding: const EdgeInsets.only(left: 14.0, right: 14.0, top: 8.0),
          dropdownMaxHeight: 300,
          dropdownWidth: 270,
          dropdownDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey[300],
          ),
          scrollbarAlwaysShow: true,
          alignment: AlignmentDirectional.center,
          offset: const Offset(-20, 0.0),
          // key: ticketDropdownKey,
          iconSize: 0.0,
          value: widget.value,
          items: TicketsFilter.values.map((TicketsFilter item) {
            return DropdownMenuItem<TicketsFilter>(
                value: item,
                child: Text(
                  item.name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500),
                ));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              context.read<TicketsCubit>().changeTicketFilter(value);
            }
          },
        ),
      ),
    );
  }
}
