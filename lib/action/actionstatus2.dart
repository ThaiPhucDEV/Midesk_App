import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';

import '../accessories/style/HexColor.dart';
import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../utils/app_string.dart';

class ActionStatusChange extends StatefulWidget {
  ActionStatusChange({
    super.key,
    required this.state,
    this.status = const [],
    required this.color,
  });

  List<Color> color;
  TicketDetailState state;

  List<String> status;
  List<int> priority = [1, 2, 3, 4];
  @override
  State<ActionStatusChange> createState() => _ActionStatusChangeState();
}

class _ActionStatusChangeState extends State<ActionStatusChange> {
  late final TicketDetailCubit cubit;
  @override
  void initState() {
    super.initState();

    cubit = BlocProvider.of<TicketDetailCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return SizedBox(
      height: size.height * 0.25,
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                var id = widget.state.ticket.id;
                widget.status.isNotEmpty
                    ? cubit.updateTicketCubit(
                        data: widget.state.ticket
                            .copyWith(status: widget.status[index].toString()),
                        id: id)
                    : cubit.updateTicketCubit(
                        data: widget.state.ticket
                            .copyWith(priority: widget.priority[index]),
                        id: id);

                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      widget.status.isNotEmpty
                          ? Text('${widget.status[index]}')
                          : convert('${widget.priority[index]}'),
                      Container(
                        color: widget.color[index],
                        height: 20.0,
                        width: 20.0,
                      )
                    ],
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  )),
            );
          },
          itemCount: widget.status.isNotEmpty
              ? widget.status.length
              : widget.priority.length,
          shrinkWrap: true),
    );
  }

  convert(String value) {
    return Column(children: [
      if (value == '0')
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
            child: Text('-'))
      else if (value == '4')
        item(value: AppString.textLow)
      else if (value == '3')
        item(value: AppString.textNormal)
      else if (value == '2')
        item(value: AppString.textHigh)
      else if (value == '1')
        item(value: AppString.textUrgent)
      else
        item(value: 'Null Value')
    ]);
  }

  Widget item({required String value}) {
    return Container(
      child: Text(
        value.toString(),
        style: TextStyle(color: Colors.black),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
    );
  }
}
