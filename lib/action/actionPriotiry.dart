import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../utils/app_string.dart';
import '../utils/funtion_common.dart';

class ActionPriorityChange extends StatefulWidget {
  ActionPriorityChange({
    super.key,
    required this.ticket,
    this.status = const [],
    required this.color,
  });

  List<Color> color;
  Ticketdetail ticket;

  List<String> status;
  List<int> priority = [1, 2, 3, 4];
  @override
  State<ActionPriorityChange> createState() => _ActionPriorityChangeState();
}

class _ActionPriorityChangeState extends State<ActionPriorityChange> {
  late TicketDetailCubit cubit;
  @override
  void initState() {
    super.initState();

    cubit = BlocProvider.of<TicketDetailCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    cubit = BlocProvider.of<TicketDetailCubit>(context);
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return SizedBox(
          height: size.height * 0.25,
          child: ListView.builder(
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    if (widget.status.isNotEmpty) {
                      cubit.updateStatusPriority(
                          dataStatus: widget.status[index].toString());

                      cubit.changeStatus();
                      cubit.isSend(
                        valueNew: true,
                      );
                      // cubit
                      //     .updateTicketCubitStatusPriority(
                      //         data: widget.ticket.copyWith(
                      //             status: widget.status[index].toString()),
                      //         id: id)
                      //     .whenComplete(() => cubit.isSend(valueNew: true));
                    } else if (widget.status.isEmpty) {
                      cubit.updateStatusPriority(
                          dataPriority: widget.priority[index]);
                      cubit.changePriority();
                      cubit.isSend(valueNew: true);
                    }

                    Navigator.pop(context);
                  },
                  child: Container(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 5.0),
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          widget.status.isNotEmpty
                              ? Text(FunctionCommon.titleStatus(
                                  widget.status[index]))
                              : convert('${widget.priority[index]}'),
                          Container(
                            color: widget.color[index],
                            height: 20.0,
                            width: 20.0,
                          )
                        ],
                      )),
                );
              },
              itemCount: widget.status.isNotEmpty
                  ? widget.status.length
                  : widget.priority.length,
              shrinkWrap: true),
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
      child: Text(
        FunctionCommon.titlePriority(value),
        style: const TextStyle(color: Colors.black),
      ),
    );
  }
}
