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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          DropdownButton<TicketsFilter>(
            // key: ticketDropdownKey,
            underline: const SizedBox(),
            iconSize: 0.0,
            value: widget.value,
            items: TicketsFilter.values.map((TicketsFilter item) {
              return DropdownMenuItem<TicketsFilter>(
                  value: item,
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<TicketsCubit>().changeTicketFilter(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
